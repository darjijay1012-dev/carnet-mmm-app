import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../domain/app_config_models.dart';

class AppConfigRepository {
  final Dio _dio;
  AppConfigRepository(this._dio);

  /// `GET /v1/config` — returns app-wide limits, maintenance, store info.
  Future<Either<Failure, AppConfigData>> fetchConfig() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.appConfig);
      return Right(AppConfigData.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `GET /v1/addresses/pincode/:pincode/serviceability` — public.
  Future<Either<Failure, PincodeLookup>> lookupPincode(String pincode) async {
    try {
      final resp = await _dio.get<dynamic>(
        ApiEndpoints.pincodeServiceability(pincode),
      );
      return Right(
        PincodeLookup.fromJson(resp.data as Map<String, dynamic>, pincode),
      );
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

class PincodeLookup {
  final String pincode;
  final bool serviceable;
  final String? city;
  final String? state;
  final int? deliveryDays;
  final bool codAvailable;

  const PincodeLookup({
    required this.pincode,
    required this.serviceable,
    this.city,
    this.state,
    this.deliveryDays,
    this.codAvailable = false,
  });

  factory PincodeLookup.fromJson(Map<String, dynamic> j, String pincode) =>
      PincodeLookup(
        pincode: pincode,
        serviceable: j['serviceable'] as bool? ?? false,
        city: j['city']?.toString(),
        state: j['state']?.toString(),
        deliveryDays: (j['deliveryDays'] as num?)?.toInt(),
        codAvailable: j['codAvailable'] as bool? ?? false,
      );
}

final appConfigRepositoryProvider = Provider<AppConfigRepository>((ref) {
  return AppConfigRepository(ref.watch(dioProvider));
});
