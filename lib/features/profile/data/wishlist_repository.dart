import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/models/product.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';

class WishlistRepository {
  final Dio _dio;
  WishlistRepository(this._dio);

  Future<Either<Failure, List<Product>>> list() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.wishlist);
      final data = resp.data;
      final list =
          data is Map ? (data['data'] as List?) ?? const [] : (data as List? ?? const []);
      return Right(list
          .map((e) => Product.fromJson((e as Map<String, dynamic>)))
          .toList());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> add(String productId) async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.wishlist,
          data: {'productId': productId});
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> remove(String productId) async {
    try {
      await _dio.delete<dynamic>(ApiEndpoints.wishlistItem(productId));
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> moveAllToCart() async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.wishlistMoveAll);
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository(ref.watch(dioProvider));
});
