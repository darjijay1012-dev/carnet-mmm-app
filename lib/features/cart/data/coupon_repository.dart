import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../presentation/providers/cart_provider.dart';

/// Where a coupon stands for this customer and their current cart.
enum CouponStatus {
  /// Applies to the cart right now.
  available,

  /// Live, but the cart doesn't qualify yet — [AvailableCoupon.reason] says
  /// why ("Add ₹120 more to use this coupon").
  locked,

  /// This customer has already used up their allowance.
  used,
}

class AvailableCoupon {
  final String code;
  final String title;
  final String? description;
  final num? minOrderValue;
  final num? maxDiscount;
  final String? type; // 'percentage' | 'flat' | 'freeship'
  final num? value;
  final DateTime? expiresAt;
  final CouponStatus status;
  final String? reason;
  final DateTime? usedAt;

  const AvailableCoupon({
    required this.code,
    required this.title,
    this.description,
    this.minOrderValue,
    this.maxDiscount,
    this.type,
    this.value,
    this.expiresAt,
    this.status = CouponStatus.available,
    this.reason,
    this.usedAt,
  });

  bool get isUsed => status == CouponStatus.used;
  bool get isApplicable => status == CouponStatus.available;

  /// Expired by the device clock — the list is cached while a screen is open,
  /// so a coupon can pass its expiry between fetch and display.
  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  static CouponStatus _status(Map<String, dynamic> j) {
    switch (j['status']?.toString()) {
      case 'used':
        return CouponStatus.used;
      case 'locked':
        return CouponStatus.locked;
      case 'available':
        return CouponStatus.available;
    }
    // Older backends sent only `eligible`.
    return j['eligible'] == false
        ? CouponStatus.locked
        : CouponStatus.available;
  }

  factory AvailableCoupon.fromJson(Map<String, dynamic> j) => AvailableCoupon(
    code: j['code']?.toString() ?? '',
    title: j['title']?.toString() ?? j['name']?.toString() ?? '',
    description: j['description']?.toString(),
    minOrderValue: (j['minOrderValue'] as num?) ?? (j['minOrder'] as num?),
    maxDiscount: (j['maxDiscount'] as num?),
    type: j['type']?.toString(),
    value: (j['value'] as num?),
    expiresAt: j['expiresAt'] != null
        ? DateTime.tryParse(j['expiresAt'].toString())?.toLocal()
        : null,
    status: _status(j),
    reason: j['reason']?.toString(),
    usedAt: j['usedAt'] != null
        ? DateTime.tryParse(j['usedAt'].toString())?.toLocal()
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
      final list = data is Map
          ? (data['data'] as List?) ?? const []
          : (data as List? ?? const []);
      return Right(
        list
            .map((e) => AvailableCoupon.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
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

/// Coupons for the signed-in customer, with each one's [CouponStatus].
///
/// Auto-disposed and re-fetched whenever it's needed again, and whenever the
/// account or the cart total changes: which coupons apply (and which are
/// used or expired) changes with all three. It used to be fetched once per app
/// session, so a used or expired coupon kept showing until a restart.
class AvailableCouponsNotifier
    extends AutoDisposeAsyncNotifier<List<AvailableCoupon>> {
  @override
  Future<List<AvailableCoupon>> build() async {
    final userId = ref.watch(sessionUserIdProvider);
    ref.watch(cartProvider.select((c) => c.valueOrNull?.summary.subtotal));
    if (userId == null) return const [];
    final res = await ref.read(couponRepositoryProvider).available();
    return res.fold(
      (f) => throw f,
      (list) => list.where((c) => !c.isExpired).toList(),
    );
  }
}

final availableCouponsProvider =
    AutoDisposeAsyncNotifierProvider<
      AvailableCouponsNotifier,
      List<AvailableCoupon>
    >(AvailableCouponsNotifier.new);
