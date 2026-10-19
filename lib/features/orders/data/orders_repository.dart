import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:path_provider/path_provider.dart';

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
      final resp = await _dio.get<dynamic>(
        ApiEndpoints.orders,
        queryParameters: {
          if (status != null) 'status': status,
          if (cursor != null) 'cursor': cursor,
          'limit': limit,
        },
      );
      final data = resp.data as Map<String, dynamic>;
      final items =
          (data['data'] as List?)
              ?.map((e) => OrderListItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final page = data['page'] as Map<String, dynamic>?;
      return Right(
        OrderPage(
          items: items,
          cursor: page?['cursor']?.toString(),
          hasMore: page?['hasMore'] as bool? ?? false,
        ),
      );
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
    PlaceOrderRequest req,
  ) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.orders,
        data: req.toJson(),
      );
      return Right(
        PlaceOrderResponse.fromJson(resp.data as Map<String, dynamic>),
      );
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/payments/verify` — hands Razorpay's success callback to the
  /// backend, which checks the signature and marks the order paid. Without
  /// this the order stayed "pending payment" unless the Razorpay webhook was
  /// configured, and the 30-minute expiry job then cancelled a paid order.
  Future<Either<Failure, Map<String, dynamic>>> verifyPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.paymentVerify,
        data: {
          'orderId': orderId,
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        },
      );
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `POST /v1/payments/cancel` — the customer left checkout without paying.
  /// Cancels the unpaid order, restocks it, returns its coupon and puts the
  /// items back in the cart. A no-op for an order that is already paid.
  Future<Either<Failure, Map<String, dynamic>>> cancelPayment(
    String orderId, {
    String? reason,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.paymentCancel,
        data: {'orderId': orderId, if (reason != null) 'reason': reason},
      );
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> quote({
    required String addressId,
    String? couponCode,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.checkoutQuote,
        data: {
          'addressId': addressId,
          if (couponCode != null) 'couponCode': couponCode,
        },
      );
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, OrderDetail>> cancel(
    String id, {
    required String reason,
    String? notes,
  }) async {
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
    required List<ReturnLine> items,
    String? notes,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.orderReturns(id),
        data: {
          'reason': reason,
          'items': [
            for (final it in items)
              {'orderItemId': it.orderItemId, 'qty': it.qty},
          ],
          if (notes != null && notes.isNotEmpty) 'notes': notes,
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

  /// Download the invoice PDF into app storage and return the saved file.
  ///
  /// Fetched through Dio rather than opened as a URL: the endpoint needs the
  /// bearer token, which an external browser never has — that is why the old
  /// "open in browser" button always failed.
  Future<Either<Failure, File>> downloadInvoice(
    String orderId, {
    String? orderNumber,
  }) async {
    try {
      final resp = await _dio.get<List<int>>(
        ApiEndpoints.orderInvoice(orderId),
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': 'application/pdf'},
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
      final bytes = resp.data;
      if (bytes == null || bytes.isEmpty) {
        return const Left(
          ServerFailure('The invoice file was empty. Please try again.'),
        );
      }
      final dir = await getApplicationDocumentsDirectory();
      final invoices = Directory(
        '${dir.path}${Platform.pathSeparator}invoices',
      );
      if (!invoices.existsSync()) invoices.createSync(recursive: true);
      final name = 'Invoice-${orderNumber ?? orderId}.pdf'.replaceAll(
        RegExp(r'[^A-Za-z0-9._-]'),
        '-',
      );
      final file = File('${invoices.path}${Platform.pathSeparator}$name');
      await file.writeAsBytes(bytes, flush: true);
      return Right(file);
    } on DioException catch (e) {
      // Error bodies arrive as bytes because of responseType; decode them so
      // the server's message ("issued once the order is confirmed") survives.
      final raw = e.response?.data;
      if (raw is List<int>) {
        try {
          final decoded = jsonDecode(utf8.decode(raw));
          return Left(
            mapError(
              DioException(
                requestOptions: e.requestOptions,
                response: Response(
                  requestOptions: e.requestOptions,
                  statusCode: e.response?.statusCode,
                  data: decoded,
                ),
                type: e.type,
              ),
            ),
          );
        } catch (_) {}
      }
      return Left(mapError(e));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

/// One line of a return request.
class ReturnLine {
  final String orderItemId;
  final int qty;
  const ReturnLine(this.orderItemId, this.qty);
}

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository(ref.watch(dioProvider));
});
