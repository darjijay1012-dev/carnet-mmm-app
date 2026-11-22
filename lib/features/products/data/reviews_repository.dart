import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';

class ReviewItem {
  final String id;
  final int rating;
  final String? title;
  final String? body;
  final String authorName;
  final List<String> photos;
  final bool verifiedBuyer;
  final DateTime? createdAt;

  const ReviewItem({
    required this.id,
    required this.rating,
    required this.authorName,
    this.title,
    this.body,
    this.photos = const [],
    this.verifiedBuyer = false,
    this.createdAt,
  });

  factory ReviewItem.fromJson(Map<String, dynamic> j) => ReviewItem(
        id: (j['id'] ?? j['_id']).toString(),
        rating: (j['rating'] as num?)?.toInt() ?? 0,
        title: j['title']?.toString(),
        // The backend's review list sends `text` / `verifiedPurchase`.
        body: (j['text'] ?? j['body'])?.toString(),
        authorName: j['authorName']?.toString() ?? j['userName']?.toString() ?? 'Anonymous',
        photos: (j['photos'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        verifiedBuyer: (j['verifiedPurchase'] ?? j['verifiedBuyer']) == true,
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'].toString())?.toLocal()
            : null,
      );
}

class ReviewsPage {
  final List<ReviewItem> items;
  final int total;
  final double averageRating;
  final Map<int, int> ratingBreakdown;
  final String? cursor;
  final bool hasMore;

  const ReviewsPage({
    required this.items,
    required this.total,
    required this.averageRating,
    required this.ratingBreakdown,
    this.cursor,
    this.hasMore = false,
  });

  factory ReviewsPage.fromJson(Map<String, dynamic> j) {
    final summary = (j['summary'] as Map?)?.cast<String, dynamic>() ?? const {};
    final breakdown = (summary['breakdown'] as Map?)?.cast<String, dynamic>() ?? const {};
    final m = <int, int>{};
    breakdown.forEach((k, v) {
      final key = int.tryParse(k);
      if (key != null) m[key] = (v as num).toInt();
    });
    final items = (j['data'] as List?)
            ?.map((e) => ReviewItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <ReviewItem>[];
    // The backend list response has no `summary`; derive it from the loaded
    // reviews rather than showing "0.0 · 0 reviews" above real reviews.
    if (summary.isEmpty && items.isNotEmpty) {
      for (final r in items) {
        if (r.rating >= 1 && r.rating <= 5) m[r.rating] = (m[r.rating] ?? 0) + 1;
      }
    }
    final rated = items.where((r) => r.rating > 0).toList();
    return ReviewsPage(
      items: items,
      total: (summary['total'] as num?)?.toInt() ?? items.length,
      averageRating: (summary['average'] as num?)?.toDouble() ??
          (rated.isEmpty
              ? 0.0
              : rated.fold<int>(0, (s, r) => s + r.rating) / rated.length),
      ratingBreakdown: m,
      cursor: (j['page'] as Map?)?['cursor']?.toString(),
      hasMore: (j['page'] as Map?)?['hasMore'] as bool? ?? false,
    );
  }
}

class ReviewsRepository {
  final Dio _dio;
  ReviewsRepository(this._dio);

  Future<Either<Failure, ReviewsPage>> list(String productId,
      {String? cursor, int limit = 20}) async {
    try {
      final resp = await _dio.get<dynamic>(
        ApiEndpoints.productReviews(productId),
        queryParameters: {
          if (cursor != null) 'cursor': cursor,
          'limit': limit,
        },
      );
      return Right(ReviewsPage.fromJson(resp.data as Map<String, dynamic>));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, ReviewItem>> submit(
    String productId, {
    required int rating,
    String? title,
    String? body,
    List<String>? photos,
  }) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.productReviews(productId),
        data: {
          'rating': rating,
          if (title != null && title.isNotEmpty) 'title': title,
          if (body != null && body.isNotEmpty) 'body': body,
          if (photos != null && photos.isNotEmpty) 'photos': photos,
        },
      );
      final data = (resp.data is Map &&
              (resp.data as Map).containsKey('review'))
          ? (resp.data as Map)['review'] as Map<String, dynamic>
          : (resp.data as Map<String, dynamic>);
      return Right(ReviewItem.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>((ref) {
  return ReviewsRepository(ref.watch(dioProvider));
});

class ProductReviewsNotifier
    extends AutoDisposeFamilyAsyncNotifier<ReviewsPage, String> {
  @override
  Future<ReviewsPage> build(String productId) async {
    final res =
        await ref.read(reviewsRepositoryProvider).list(productId);
    return res.fold((f) => throw f, (d) => d);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await ref.read(reviewsRepositoryProvider).list(arg);
      return res.fold((f) => throw f, (d) => d);
    });
  }
}

final productReviewsProvider = AutoDisposeAsyncNotifierProviderFamily<
    ProductReviewsNotifier, ReviewsPage, String>(ProductReviewsNotifier.new);
