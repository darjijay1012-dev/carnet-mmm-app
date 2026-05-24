import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../domain/cart_models.dart';

class CartRepository {
  final Dio _dio;
  CartRepository(this._dio);

  Future<Either<Failure, CartData>> getCart() => _wrap(
        () => _dio.get<dynamic>(ApiEndpoints.cart),
      );

  Future<Either<Failure, CartData>> addItem({
    required String productId,
    String? variantId,
    int qty = 1,
  }) =>
      _wrap(
        () => _dio.post<dynamic>(ApiEndpoints.cartItems, data: {
          'productId': productId,
          if (variantId != null) 'variantId': variantId,
          'qty': qty,
        }),
      );

  Future<Either<Failure, CartData>> updateItem(String itemId, int qty) => _wrap(
        () => _dio.patch<dynamic>(ApiEndpoints.cartItem(itemId), data: {
          'qty': qty,
        }),
      );

  Future<Either<Failure, CartData>> removeItem(String itemId) => _wrap(
        () => _dio.delete<dynamic>(ApiEndpoints.cartItem(itemId)),
      );

  Future<Either<Failure, CartData>> clear() =>
      _wrap(() => _dio.delete<dynamic>(ApiEndpoints.cart));

  Future<Either<Failure, CartData>> applyCoupon(String code) => _wrap(
        () => _dio.post<dynamic>(ApiEndpoints.cartCoupon, data: {'code': code}),
      );

  Future<Either<Failure, CartData>> removeCoupon() =>
      _wrap(() => _dio.delete<dynamic>(ApiEndpoints.cartCoupon));

  Future<Either<Failure, CartData>> _wrap(
      Future<Response<dynamic>> Function() call) async {
    try {
      final resp = await call();
      return Right(CartData.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(ref.watch(dioProvider));
});
