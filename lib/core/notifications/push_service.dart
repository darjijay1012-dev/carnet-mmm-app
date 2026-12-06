import 'dart:async' show unawaited;
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/bulk_requests/presentation/providers/bulk_requests_provider.dart';
import '../../features/home/data/notifications_repository.dart';
import '../network/api_endpoints.dart';
import '../network/network_providers.dart';
import '../router/app_router.dart';
import '../router/app_routes.dart';

/// FCM background handler. Must be a top-level function. The OS renders the
/// notification tray entry itself; we don't need to do work here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

/// Firebase Cloud Messaging integration for device push.
///
/// Design goal: **never crash the app**. If Firebase isn't configured yet
/// (no `google-services.json` / `firebase_options.dart`), [init] catches the
/// failure and simply leaves push disabled — the in-app notification feed
/// (`GET /notifications`, the bell) keeps working regardless. Once the Firebase
/// project files are added (see PUSH_SETUP docs) device push activates with no
/// further code changes.
class PushService {
  PushService(this._ref);

  final Ref _ref;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  bool _available = false;
  bool _localNotificationsReady = false;
  String? _registeredToken;

  /// Deep link from a tapped notification that arrived before the router left
  /// the splash/onboarding screens. Opened as soon as it does.
  String? _pendingLink;
  VoidCallback? _routerListener;

  static const _androidChannel = AndroidNotificationChannel(
    'carnet_orders',
    'Order updates',
    description: 'Order and account updates from Carnet',
    importance: Importance.high,
  );

  /// Why push is unavailable, or null when it is working. Read by debug UI so
  /// a broken Firebase config is visible on the device instead of only in logs.
  String? _disabledReason;

  bool get isAvailable => _available;
  String? get disabledReason => _disabledReason;

  /// Records why push is off and makes it impossible to miss in a debug build.
  ///
  /// This used to be a single `debugPrint`, which is why a completely absent
  /// `google-services.json` looked identical to "the backend didn't send
  /// anything" for an entire debugging cycle. A misconfigured Firebase must
  /// never present as a healthy app that simply has no notifications.
  void _disable(String reason, [Object? error]) {
    _available = false;
    _disabledReason = reason;
    final detail = error == null ? '' : '\n  cause: $error';
    debugPrint(
      '╔══════════════════════════════════════════════════════════════\n'
      '║ PUSH NOTIFICATIONS ARE DISABLED\n'
      '║ $reason$detail\n'
      '║ Device push will NOT arrive. The in-app bell still works.\n'
      '║ Fix: see carnet_mmm_app/PUSH_SETUP.md\n'
      '╚══════════════════════════════════════════════════════════════',
    );
    // Surfaces in the IDE "Errors" pane and in `flutter run` output with a
    // stack trace, unlike debugPrint which scrolls past unnoticed.
    assert(() {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error ?? StateError(reason),
          library: 'PushService',
          context: ErrorDescription(reason),
        ),
      );
      return true;
    }());
  }

  /// Initialise Firebase + FCM listeners. Safe to call once at startup.
  Future<void> init() async {
    if (_available) return;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      _disable(
        'Firebase.initializeApp() failed — google-services.json / '
        'GoogleService-Info.plist is missing or does not match the app id.',
        e,
      );
      return;
    }
    _available = true;
    _disabledReason = null;

    await _initialiseLocalNotifications();

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final messaging = FirebaseMessaging.instance;
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        // Not a misconfiguration — the user said no. Push genuinely won't
        // arrive, so say so plainly rather than leaving it to guesswork.
        debugPrint(
          'PushService: notification permission DENIED by the user. '
          'Device push will not arrive until it is granted in system settings.',
        );
      }
    } catch (e) {
      debugPrint('PushService: requestPermission failed ($e)');
    }

    // Keep the backend in sync when FCM rotates the token.
    messaging.onTokenRefresh.listen(_registerToken);

    // Refresh the in-app feed when a push arrives / is tapped so the bell and
    // notifications screen stay current.
    FirebaseMessaging.onMessage.listen((message) {
      // FCM deliberately does not show an OS notification while the app is
      // open. Render one locally so a foreground test has the same visible
      // result as a background/terminated delivery.
      unawaited(_showForegroundNotification(message));
      _refreshFeed();
      _refreshAbout(message);
    });
    // Tapping a notification opens what it is about (order detail/tracking)
    // instead of just launching the app on the home screen.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _refreshFeed();
      _refreshAbout(message);
      _openDeepLink(message.data['deepLink']?.toString());
    });
    try {
      final initial = await messaging.getInitialMessage();
      if (initial != null) _openDeepLink(initial.data['deepLink']?.toString());
    } catch (e) {
      debugPrint('PushService: getInitialMessage failed ($e)');
    }

    await syncToken();
  }

  /// Register (or refresh) the current device token with the backend. Call this
  /// right after a successful sign-in. No-op for guests or when push is off.
  Future<void> syncToken() async {
    if (!_available) {
      debugPrint(
        'PushService: syncToken() skipped — push is disabled '
        '($_disabledReason). No device token will reach the backend, so this '
        'account will receive nothing.',
      );
      return;
    }
    if (!_ref.read(authProvider).isAuthenticated) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        debugPrint(
          'PushService: getToken() returned empty. On Android this usually '
          'means Google Play Services is unavailable (emulator without Play).',
        );
        return;
      }
      await _registerToken(token);
    } catch (e) {
      debugPrint('PushService: getToken failed ($e)');
    }
  }

  /// Hands this device's token to the logout call, which detaches it from the
  /// account while the session is still valid, and forgets it locally so the
  /// next sign-in registers it afresh for the new account. (Keeping it made
  /// [_registerToken] skip the new account as "already registered".)
  Future<String?> takeTokenForLogout() async {
    var token = _registeredToken;
    _registeredToken = null;
    if (token == null && _available) {
      try {
        token = await FirebaseMessaging.instance.getToken();
      } catch (_) {
        // No token to detach; the backend also moves a token to whichever
        // account registers it next.
      }
    }
    return token;
  }

  /// Remove the current device token when the session ends without an
  /// explicit logout (e.g. it expired). Best-effort: normal logout detaches
  /// the token through [takeTokenForLogout] instead.
  Future<void> unregister() async {
    final token = _registeredToken;
    _registeredToken = null;
    if (!_available || token == null) return;
    try {
      await _ref
          .read(dioProvider)
          .delete<dynamic>(ApiEndpoints.pushToken(token));
    } catch (_) {
      // best-effort
    }
  }

  Future<void> _registerToken(String token) async {
    if (token == _registeredToken) return;
    if (!_ref.read(authProvider).isAuthenticated) return;
    try {
      await _ref
          .read(dioProvider)
          .post<dynamic>(
            ApiEndpoints.pushTokens,
            data: {
              'token': token,
              'platform': Platform.isIOS ? 'ios' : 'android',
            },
          );
      _registeredToken = token;
      debugPrint('PushService: device token registered');
    } catch (e) {
      debugPrint('PushService: token registration failed ($e)');
    }
  }

  Future<void> _initialiseLocalNotifications() async {
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Firebase Messaging owns the permission prompt on iOS. Avoid asking
        // the same question a second time through the local-notifications API.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _localNotifications.initialize(
        settings,
        onDidReceiveNotificationResponse: (response) =>
            _openDeepLink(response.payload),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_androidChannel);
      _localNotificationsReady = true;
    } catch (e) {
      // FCM can still render background notifications if the local plugin has
      // a device-specific problem, so keep device push available.
      debugPrint('PushService: local notification setup failed ($e)');
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (!_localNotificationsReady) return;

    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    try {
      await _localNotifications.show(
        // 32-bit id: Android rejects anything larger.
        (message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch) &
            0x7fffffff,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'carnet_orders',
            'Order updates',
            channelDescription: 'Order and account updates from Carnet',
            icon: 'ic_notification',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            presentBanner: true,
            presentList: true,
          ),
        ),
        payload: message.data['deepLink']?.toString(),
      );
    } catch (e) {
      debugPrint('PushService: failed to show foreground notification ($e)');
    }
  }

  /// Navigate to an in-app route carried by a notification (`/order/<id>`,
  /// `/order/track?orderId=<id>`, `/bulk-requests/<id>`). Anything that is not
  /// an app path is ignored.
  void _openDeepLink(String? link) {
    if (link == null || !link.startsWith('/')) return;
    final GoRouter router;
    try {
      router = _ref.read(appRouterProvider);
    } catch (_) {
      return;
    }
    if (_isBooting(router)) {
      // Splash would replace anything pushed now with its own `go(home)`.
      _pendingLink = link;
      _routerListener ??= () {
        final pending = _pendingLink;
        if (pending == null || _isBooting(router)) return;
        _pendingLink = null;
        router.routerDelegate.removeListener(_routerListener!);
        _routerListener = null;
        router.push(pending);
      };
      router.routerDelegate.addListener(_routerListener!);
      return;
    }
    router.push(link);
  }

  bool _isBooting(GoRouter router) {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    return path.isEmpty ||
        path == AppRoutes.splash ||
        path == AppRoutes.onboarding;
  }

  void _refreshFeed() {
    try {
      _ref.read(notificationsProvider.notifier).refresh();
    } catch (_) {}
  }

  /// Reloads whatever the push is about, so a screen that is already open
  /// (e.g. a bulk request the team just quoted or marked paid) isn't stale.
  void _refreshAbout(RemoteMessage message) {
    final link = message.data['deepLink']?.toString() ?? '';
    if (!link.startsWith(AppRoutes.bulkRequests)) return;
    try {
      _ref.invalidate(bulkRequestDetailProvider);
      _ref.invalidate(bulkRequestsProvider);
    } catch (_) {}
  }
}

final pushServiceProvider = Provider<PushService>((ref) => PushService(ref));
