import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../domain/home_banner.dart';

/// `/v1/home/*` — home feed reads.
class HomeRepository {
  final Dio _dio;
  HomeRepository(this._dio);

  /// `GET /home/banners` → `{ hero: [...], promoTiles: [...] }`.
  Future<Either<Failure, HomeBanners>> getBanners() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.homeBanners);
      final data = resp.data as Map<String, dynamic>;
      return Right(HomeBanners(
        hero: (data['hero'] as List?)
                ?.map((e) => HomeBanner.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        promoTiles: (data['promoTiles'] as List?)
                ?.map((e) => HomeBanner.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      ));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}
