import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/models/product.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../domain/product_models.dart';

/// `/v1/products/*` — catalogue reads (list, collections, detail).
class ProductsRepository {
  final Dio _dio;
  ProductsRepository(this._dio);

  /// `GET /products` — cursor paginated. Returns `{ data, page:{cursor,hasMore}, facets }`.
  Future<Either<Failure, ProductPage>> listProducts({
    String? category,
    String? subcategory,
    List<String>? brands,
    num? minPrice,
    num? maxPrice,
    int? rating,
    String? sort,
    String? search,
    String? cursor,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'limit': limit,
        if (category != null) 'category': category,
        if (subcategory != null) 'subcategory': subcategory,
        if (brands != null && brands.isNotEmpty) 'brand': brands.join(','),
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        if (rating != null) 'rating': rating,
        if (sort != null) 'sort': sort,
        if (search != null && search.isNotEmpty) 'q': search,
        if (cursor != null) 'cursor': cursor,
      };
      final resp =
          await _dio.get<dynamic>(ApiEndpoints.products, queryParameters: query);
      final data = resp.data as Map<String, dynamic>;
      final items = (data['data'] as List?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final page = data['page'] as Map<String, dynamic>?;
      return Right(ProductPage(
        items: items,
        cursor: page?['cursor']?.toString(),
        hasMore: page?['hasMore'] as bool? ?? false,
      ));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `GET /products/collections` → `{ collections: [{key,title,products}] }`.
  Future<Either<Failure, List<ProductCollection>>> collections() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.productCollections);
      final data = resp.data as Map<String, dynamic>;
      final cols = (data['collections'] as List?)
              ?.map((e) => ProductCollection.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      return Right(cols);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  /// `GET /products/:id` — accepts a product id or slug.
  Future<Either<Failure, ProductDetail>> getProduct(String idOrSlug) async {
    try {
      final resp =
          await _dio.get<dynamic>(ApiEndpoints.productDetail(idOrSlug));
      return Right(ProductDetail.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}
