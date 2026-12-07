import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_endpoints.dart';

/// Whether the device can actually reach us.
enum NetworkStatus {
  /// Verified: a request got through.
  online,

  /// No usable connection — either the OS says so, or it claims a network but
  /// nothing answers on it.
  offline,

  /// The phone has internet but the API has not answered yet (deploying,
  /// restarting, under load). Shown as a wait, never as "offline".
  waking,
}

/// Connectivity, with a reachability check rather than just the OS signal.
///
/// `connectivity_plus` reports what the device is *attached* to, which is not
/// the same question as "can I reach the server". Captive-portal wifi, a
/// hotspot with no data left and an airplane-mode toggle that has not settled
/// all report a connection while every request fails. The OS signal is used as
/// a fast hint; a real HEAD against the API decides.
class ConnectivityService {
  ConnectivityService() {
    _sub = Connectivity().onConnectivityChanged.listen(_onOsSignalChanged);
    unawaited(refresh());
  }

  final _controller = StreamController<NetworkStatus>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _sub;
  NetworkStatus _status = NetworkStatus.online;
  bool _checking = false;

  Stream<NetworkStatus> get stream => _controller.stream;
  NetworkStatus get status => _status;

  void _set(NetworkStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  Future<void> _onOsSignalChanged(List<ConnectivityResult> results) async {
    // The OS saying "none" is trustworthy and instant; anything else still
    // needs proving.
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      _set(NetworkStatus.offline);
      return;
    }
    await refresh();
  }

  /// Probes the API. Returns the resulting status.
  ///
  /// "Offline" only when neither the API nor the internet probe answers. A
  /// slow API with working internet is [NetworkStatus.waking]: telling the
  /// customer they are offline when they are not sends them to their router
  /// for nothing.
  Future<NetworkStatus> refresh() async {
    if (_checking) return _status;
    _checking = true;
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.isEmpty ||
          results.every((r) => r == ConnectivityResult.none)) {
        _set(NetworkStatus.offline);
        return _status;
      }

      // Ask the API and a neutral internet endpoint at the same time, so "is
      // the phone online?" is answered in seconds whatever state the API is in.
      final probes = await Future.wait([
        _reach(_apiProbe, const Duration(seconds: 6)),
        _reach(_internetProbe, const Duration(seconds: 6)),
      ]);
      final apiUp = probes[0];
      final internetUp = probes[1];
      if (apiUp) {
        _set(NetworkStatus.online);
        return _status;
      }
      if (!internetUp) {
        // Neither answered: the phone really has no usable connection.
        _set(NetworkStatus.offline);
        return _status;
      }

      // The internet works but the API is slow (deploying, restarting, under
      // load). That is never "you're offline": show the waiting banner, give
      // it a moment, then step back and let screens show their own
      // "server problem" state if requests still fail.
      _set(NetworkStatus.waking);
      await _reach(_apiProbe, const Duration(seconds: 20));
      _set(NetworkStatus.online);
      return _status;
    } finally {
      _checking = false;
    }
  }

  static final Uri _apiProbe = Uri.parse('${ApiEndpoints.host}/health');

  /// Android's own captive-portal check: tiny, fast, served worldwide, and
  /// independent of our server, so it answers "does this phone have internet"
  /// without involving the API at all.
  static final Uri _internetProbe =
      Uri.parse('https://connectivitycheck.gstatic.com/generate_204');

  /// One lightweight GET. Any HTTP answer at all counts as reachable.
  Future<bool> _reach(Uri uri, Duration timeout) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.getUrl(uri).timeout(timeout);
      final res = await req.close().timeout(timeout);
      await res.drain<void>();
      // Any answer at all proves reachability; the status code is the API's
      // business, not connectivity's.
      return true;
    } on TimeoutException {
      return false;
    } on SocketException {
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('Reachability probe failed: $e');
      return false;
    } finally {
      client.close(force: true);
    }
  }

  void dispose() {
    _sub?.cancel();
    _controller.close();
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(service.dispose);
  return service;
});

/// The current network status, for screens that change what they render.
final networkStatusProvider = StreamProvider<NetworkStatus>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.stream;
});

/// Convenience: true when we know we cannot reach the API.
final isOfflineProvider = Provider<bool>((ref) {
  return ref.watch(networkStatusProvider).valueOrNull == NetworkStatus.offline;
});
