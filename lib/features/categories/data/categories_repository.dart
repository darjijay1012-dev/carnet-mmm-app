import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../domain/category_models.dart';

/// `/v1/categories/*` — category tree reads.
class CategoriesRepository {
  final Dio _dio;
  CategoriesRepository(this._dio);

  /// `GET /categories` → `{ data: [CategoryItem] }` (subcategories embedded).
  Future<Either<Failure, List<CategoryItem>>> listCategories() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.categories);
      final data = resp.data as Map<String, dynamic>;
      final list = (data['data'] as List?)
              ?.map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Right(list);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `GET /categories/:slug` → a single category (with promoted products etc.).
  Future<Either<Failure, CategoryItem>> getCategoryBySlug(String slug) async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.categoryBySlug(slug));
      return Right(CategoryItem.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}
