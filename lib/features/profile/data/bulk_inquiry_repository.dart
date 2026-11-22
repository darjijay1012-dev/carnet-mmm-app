import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';

class BulkInquiryDraft {
  final String name;
  final String? institution;
  final String productsNeeded;
  final String? quantity;
  final DateTime? requiredBy;
  final String phone;
  final String? email;
  final String? notes;

  const BulkInquiryDraft({
    required this.name,
    required this.productsNeeded,
    required this.phone,
    this.institution,
    this.quantity,
    this.requiredBy,
    this.email,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        if (institution != null) 'institution': institution,
        'productsNeeded': productsNeeded,
        if (quantity != null) 'quantity': quantity,
        if (requiredBy != null) 'requiredBy': requiredBy!.toIso8601String(),
        'phone': phone,
        if (email != null) 'email': email,
        if (notes != null) 'notes': notes,
      };
}

class BulkInquiry {
  final String id;
  final String status;
  final String productsNeeded;
  final DateTime? createdAt;

  const BulkInquiry({
    required this.id,
    required this.status,
    required this.productsNeeded,
    this.createdAt,
  });

  factory BulkInquiry.fromJson(Map<String, dynamic> j) => BulkInquiry(
        id: (j['id'] ?? j['_id']).toString(),
        status: j['status']?.toString() ?? 'pending',
        productsNeeded: j['productsNeeded']?.toString() ?? '',
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString())?.toLocal()
            : null,
      );
}

class BulkInquiryRepository {
  final Dio _dio;
  BulkInquiryRepository(this._dio);

  Future<Either<Failure, BulkInquiry>> submit(BulkInquiryDraft draft) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.bulkInquiries,
        data: draft.toJson(),
      );
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      return Right(BulkInquiry.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, List<BulkInquiry>>> mine() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.bulkInquiriesMine);
      final data = resp.data;
      final list =
          data is Map ? (data['data'] as List?) ?? const [] : (data as List? ?? const []);
      return Right(list
          .map((e) => BulkInquiry.fromJson(e as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final bulkInquiryRepositoryProvider = Provider<BulkInquiryRepository>((ref) {
  return BulkInquiryRepository(ref.watch(dioProvider));
});
