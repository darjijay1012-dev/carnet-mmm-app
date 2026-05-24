import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';

class AvailableCoupon {
  final String code;
  final String title;
  final String? description;
  final num? minOrderValue;
  final num? maxDiscount;
  final String? type; // 'percentage' | 'flat'
  final num? value;
  final DateTime? expiresAt;

  const AvailableCoupon({
    required this.code,
    required this.title,
    this.description,
    this.minOrderValue,
    this.maxDiscount,
    this.type,
    this.value,
    this.expiresAt,
  });

  factory AvailableCoupon.fromJson(Map<String, dynamic> j) => AvailableCoupon(
        code: j['code']?.toString() ?? '',
        title: j['title']?.toString() ?? j['name']?.toString() ?? '',
        description: j['description']?.toString(),
        minOrderValue: (j['minOrderValue'] as num?),
        maxDiscount: (j['maxDiscount'] as num?),
        type: j['type']?.toString(),
        value: (j['value'] as num?),
        expiresAt: j['expiresAt'] != null
            ? DateTime.tryParse(j['expiresAt'].toString())
            : null,
      );
}

class CouponRepository {
  final Dio _dio;
  CouponRepository(this._dio);

  Future<Either<Failure, List<AvailableCoupon>>> available() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.availableCoupons);
      final data = resp.data;
      final list =
          data is Map ? (data['data'] as List?) ?? const [] : (data as List? ?? const []);
      return Right(list
          .map((e) => AvailableCoupon.fromJson(e as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> validate({
    required String code,
    required num subtotal,
    List<String>? productIds,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.couponValidate,
        data: {
          'code': code,
          'subtotal': subtotal,
          if (productIds != null) 'productIds': productIds,
        },
      );
      return Right((resp.data as Map).cast<String, dynamic>());
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final couponRepositoryProvider = Provider<CouponRepository>((ref) {
  return CouponRepository(ref.watch(dioProvider));
});

class AvailableCouponsNotifier extends AsyncNotifier<List<AvailableCoupon>> {
  @override
  Future<List<AvailableCoupon>> build() async {
    final res = await ref.read(couponRepositoryProvider).available();
    return res.fold((f) => throw f, (d) => d);
  }
}

final availableCouponsProvider =
    AsyncNotifierProvider<AvailableCouponsNotifier, List<AvailableCoupon>>(
        AvailableCouponsNotifier.new);
