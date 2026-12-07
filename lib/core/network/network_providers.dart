import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';
import 'dio_client.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

/// Single secure token store shared by the Dio client and the auth repository.
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// The configured [Dio] instance used by every repository. On an unrecoverable
/// 401 it flips the auth state to unauthenticated so the router sends the user
/// back to login.
/// True while the API is being retried because it is slow to answer — a
/// slow API (deploy / restart). Screens show "Taking longer than usual…"
/// instead of a spinner that looks stuck.
class ApiWakingNotifier extends Notifier<bool> {
  Timer? _clear;
  bool _disposed = false;

  @override
  bool build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _clear?.cancel();
    });
    return false;
  }

  /// Set while retries are in flight, and cleared on a quiet period rather
  /// than on success: the retry that succeeds is not reported back here, and
  /// a banner stuck on forever would be worse than one that lingers briefly.
  void markWaking() {
    state = true;
    _clear?.cancel();
    _clear = Timer(const Duration(seconds: 12), () {
      if (!_disposed) state = false;
    });
  }
}

final apiWakingProvider =
    NotifierProvider<ApiWakingNotifier, bool>(ApiWakingNotifier.new);

final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final client = DioClient(
    tokenStorage: tokenStorage,
    onSessionExpired: () => ref.read(authProvider.notifier).onSessionExpired(),
    onApiWaking: () => ref.read(apiWakingProvider.notifier).markWaking(),
  );
  return client.dio;
});
