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
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final client = DioClient(
    tokenStorage: tokenStorage,
    onSessionExpired: () => ref.read(authProvider.notifier).onSessionExpired(),
  );
  return client.dio;
});
