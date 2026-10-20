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

  /// Connected, but the API has not answered yet. Render's free tier sleeps,
  /// and the first request after that takes 20–50 seconds, which is long
  /// enough that a bare spinner reads as broken.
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
  /// A slow answer is reported as [NetworkStatus.waking] rather than offline:
  /// the server is there, it is just cold, and telling the customer they are
  /// offline when they are not is worse than telling them to wait.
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

      final reachable = await _reach(const Duration(seconds: 6));
      if (reachable) {
        _set(NetworkStatus.online);
        return _status;
      }

      // Nothing in 6s. Either we are offline, or the API is waking up. Give it
      // a longer window before calling it: a cold Render instance commonly
      // takes 20–50s, and a wrong "you're offline" sends people to their
      // router for no reason.
      _set(NetworkStatus.waking);
      final woke = await _reach(const Duration(seconds: 50));
      _set(woke ? NetworkStatus.online : NetworkStatus.offline);
      return _status;
    } finally {
      _checking = false;
    }
  }

  /// One lightweight request against the API host.
  Future<bool> _reach(Duration timeout) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final uri = Uri.parse('${ApiEndpoints.host}/health');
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
