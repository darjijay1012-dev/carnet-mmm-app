import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../domain/bulk_request_draft.dart';
import '../domain/bulk_request_models.dart';

/// `/v1/bulk-requests` — the customer's side of bulk ordering.
class BulkRequestsRepository {
  final Dio _dio;
  BulkRequestsRepository(this._dio);

  /// Unwraps `{ data: {...} }` or a bare object.
  static Map<String, dynamic> _object(dynamic body) {
    if (body is Map) {
      final inner = body['data'];
      final m = inner is Map ? inner : body;
      return m.map((k, v) => MapEntry(k.toString(), v));
    }
    throw const FormatException('Unexpected response');
  }

  /// Unwraps `{ data: [...] }` or a bare list.
  static List<Map<String, dynamic>> _list(dynamic body) {
    final raw = body is Map ? body['data'] : body;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  Future<Either<Failure, BulkRequest>> create(BulkRequestDraft draft) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.bulkRequests,
        data: draft.toJson(),
      );
      return Right(BulkRequest.fromJson(_object(resp.data)));
    } on FormatException {
      return const Left(UnknownFailure());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, List<BulkRequest>>> list() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.bulkRequests);
      return Right(_list(resp.data).map(BulkRequest.fromJson).toList());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, BulkRequest>> get(String id) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.bulkRequest(id));
      return Right(BulkRequest.fromJson(_object(resp.data)));
    } on FormatException {
      return const Left(UnknownFailure());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// A short-lived link to the invoice PDF. Fails with code `NO_INVOICE`
  /// (404) while the team has not issued one.
  Future<Either<Failure, String>> invoiceUrl(String id) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.bulkRequestInvoice(id));
      final url = _object(resp.data)['url']?.toString() ?? '';
      if (url.isEmpty) {
        return const Left(
          ServerFailure("The invoice isn't ready yet.", code: 'NO_INVOICE'),
        );
      }
      return Right(url);
    } on FormatException {
      return const Left(UnknownFailure());
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final bulkRequestsRepositoryProvider = Provider<BulkRequestsRepository>(
  (ref) => BulkRequestsRepository(ref.watch(dioProvider)),
);
