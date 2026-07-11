import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../auth/presentation/providers/auth_provider.dart';

/// `/v1/search/*` — discovery data for the search screen (trending terms and
/// the signed-in user's recent searches). Both endpoints return `{ data: [...] }`.
class SearchRepository {
  final Dio _dio;
  SearchRepository(this._dio);

  List<String> _terms(dynamic data) {
    final list = data is Map ? (data['data'] as List?) ?? const [] : const [];
    return list.map((e) => e.toString()).toList();
  }

  Future<Either<Failure, List<String>>> trending() async {
    try {
      final resp = await _dio.get<dynamic>('${ApiEndpoints.search}/trending');
      return Right(_terms(resp.data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, List<String>>> recent() async {
    try {
      final resp = await _dio.get<dynamic>('${ApiEndpoints.search}/recent');
      return Right(_terms(resp.data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> clearRecent() async {
    try {
      await _dio.delete<dynamic>('${ApiEndpoints.search}/recent');
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(dioProvider));
});

/// Trending search terms (public). Empty list on any failure so the search
/// screen degrades gracefully.
final trendingSearchesProvider = FutureProvider<List<String>>((ref) async {
  final res = await ref.watch(searchRepositoryProvider).trending();
  return res.fold((_) => const <String>[], (d) => d);
});

/// The signed-in user's recent searches. Empty for guests or on failure.
class RecentSearchesNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    if (!ref.watch(authProvider).isAuthenticated) return const [];
    final res = await ref.read(searchRepositoryProvider).recent();
    return res.fold((_) => const <String>[], (d) => d);
  }

  Future<void> clear() async {
    await ref.read(searchRepositoryProvider).clearRecent();
    state = const AsyncData([]);
  }
}

final recentSearchesProvider =
    AsyncNotifierProvider<RecentSearchesNotifier, List<String>>(
        RecentSearchesNotifier.new);
