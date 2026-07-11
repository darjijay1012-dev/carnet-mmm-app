import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/home/data/notifications_repository.dart';
import '../network/api_endpoints.dart';
import '../network/network_providers.dart';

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
  bool _available = false;
  String? _registeredToken;

  /// Initialise Firebase + FCM listeners. Safe to call once at startup.
  Future<void> init() async {
    if (_available) return;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('PushService: Firebase not configured — push disabled ($e)');
      return;
    }
    _available = true;

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final messaging = FirebaseMessaging.instance;
    try {
      await messaging.requestPermission(alert: true, badge: true, sound: true);
    } catch (_) {
      // permission APIs vary by platform; ignore failures.
    }

    // Keep the backend in sync when FCM rotates the token.
    messaging.onTokenRefresh.listen(_registerToken);

    // Refresh the in-app feed when a push arrives / is tapped so the bell and
    // notifications screen stay current.
    FirebaseMessaging.onMessage.listen((_) => _refreshFeed());
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _refreshFeed());

    await syncToken();
  }

  /// Register (or refresh) the current device token with the backend. Call this
  /// right after a successful sign-in. No-op for guests or when push is off.
  Future<void> syncToken() async {
    if (!_available) return;
    if (!_ref.read(authProvider).isAuthenticated) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) await _registerToken(token);
    } catch (e) {
      debugPrint('PushService: getToken failed ($e)');
    }
  }

  /// Remove the current device token on logout so a signed-out phone stops
  /// receiving this account's pushes.
  Future<void> unregister() async {
    final token = _registeredToken;
    _registeredToken = null;
    if (!_available || token == null) return;
    try {
      await _ref.read(dioProvider).delete<dynamic>(ApiEndpoints.pushToken(token));
    } catch (_) {
      // best-effort
    }
  }

  Future<void> _registerToken(String token) async {
    if (token == _registeredToken) return;
    if (!_ref.read(authProvider).isAuthenticated) return;
    try {
      await _ref.read(dioProvider).post<dynamic>(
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

  void _refreshFeed() {
    try {
      _ref.read(notificationsProvider.notifier).refresh();
    } catch (_) {}
  }
}

final pushServiceProvider = Provider<PushService>((ref) => PushService(ref));
