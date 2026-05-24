import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../domain/order_models.dart';

class OrdersRepository {
  final Dio _dio;
  OrdersRepository(this._dio);

  Future<Either<Failure, OrderPage>> list({
    String? status, // 'active' | 'delivered' | 'cancelled' | 'returns'
    String? cursor,
    int limit = 20,
  }) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.orders, queryParameters: {
        if (status != null) 'status': status,
        if (cursor != null) 'cursor': cursor,
        'limit': limit,
      });
      final data = resp.data as Map<String, dynamic>;
      final items = (data['data'] as List?)
              ?.map((e) => OrderListItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final page = data['page'] as Map<String, dynamic>?;
      return Right(OrderPage(
        items: items,
        cursor: page?['cursor']?.toString(),
        hasMore: page?['hasMore'] as bool? ?? false,
      ));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, OrderDetail>> detail(String id) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.orderById(id));
      return Right(OrderDetail.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, PlaceOrderResponse>> placeOrder(
      PlaceOrderRequest req) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.orders,
        data: req.toJson(),
      );
      return Right(
          PlaceOrderResponse.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> quote({
    required String addressId,
    String? couponCode,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(ApiEndpoints.checkoutQuote, data: {
        'addressId': addressId,
        if (couponCode != null) 'couponCode': couponCode,
      });
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, OrderDetail>> cancel(String id,
      {required String reason, String? notes}) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.orderCancel(id),
        data: {
          'reason': reason,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );
      return Right(OrderDetail.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> reorder(String id) async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.orderReorder(id));
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> requestReturn(
    String id, {
    required String reason,
    String? description,
    List<String>? itemIds,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.orderReturns(id),
        data: {
          'reason': reason,
          if (description != null) 'description': description,
          if (itemIds != null && itemIds.isNotEmpty) 'itemIds': itemIds,
        },
      );
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> tracking(String id) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.orderTracking(id));
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  String invoiceUrl(String orderId) =>
      '${ApiEndpoints.baseUrl}${ApiEndpoints.orderInvoice(orderId)}';
}

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository(ref.watch(dioProvider));
});
