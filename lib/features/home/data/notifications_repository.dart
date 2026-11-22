import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class AppNotification {
  final String id;

  /// Backend `NOTIFICATION_TYPES` value. Kept as a raw String, not an enum, so
  /// a type added on the backend after this build shipped still deserialises —
  /// see `core/notifications/notification_type.dart`.
  final String type;
  final String title;
  final String body;
  final String? imageUrl;
  final String? deepLink;
  final bool read;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    this.type = '',
    required this.title,
    required this.body,
    this.imageUrl,
    this.deepLink,
    this.read = false,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: (j['id'] ?? j['_id']).toString(),
    type: j['type']?.toString() ?? '',
    title: j['title']?.toString() ?? '',
    body: j['body']?.toString() ?? '',
    imageUrl: j['imageUrl']?.toString(),
    deepLink: j['deepLink']?.toString(),
    read: j['read'] as bool? ?? j['isRead'] as bool? ?? false,
    createdAt: j['createdAt'] != null
        ? DateTime.tryParse(j['createdAt'].toString())?.toLocal()
        : null,
  );

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    title: title,
    body: body,
    imageUrl: imageUrl,
    deepLink: deepLink,
    read: read ?? this.read,
    createdAt: createdAt,
  );
}

class NotificationsRepository {
  final Dio _dio;
  NotificationsRepository(this._dio);

  Future<Either<Failure, List<AppNotification>>> list({int limit = 50}) async {
    try {
      final resp = await _dio.get<dynamic>(
        ApiEndpoints.notifications,
        queryParameters: {'limit': limit},
      );
      final data = resp.data;
      final list = data is Map
          ? (data['data'] as List?) ?? const []
          : (data as List? ?? const []);
      return Right(
        list
            .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> markRead(String id) async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.notificationRead(id));
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> markAllRead() async {
    try {
      await _dio.post<dynamic>(ApiEndpoints.notificationsReadAll);
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepository(ref.watch(dioProvider));
});

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  NotificationsRepository get _repo =>
      ref.read(notificationsRepositoryProvider);

  @override
  Future<List<AppNotification>> build() async {
    // Rebuilt from scratch whenever the signed-in account changes, so the
    // next person to sign in never sees the previous account's feed.
    final userId = ref.watch(sessionUserIdProvider);
    if (userId == null) return const [];
    final res = await _repo.list();
    return res.fold((f) => throw f, (d) => d);
  }

  Future<void> markRead(String id) async {
    final res = await _repo.markRead(id);
    if (res.isRight()) {
      state = AsyncData(
        (state.value ?? const [])
            .map((n) => n.id == id ? n.copyWith(read: true) : n)
            .toList(),
      );
    }
  }

  Future<void> markAllRead() async {
    final res = await _repo.markAllRead();
    if (res.isRight()) await refresh();
  }

  Future<void> refresh() async {
    if (ref.read(sessionUserIdProvider) == null) {
      state = const AsyncData([]);
      return;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _repo.list();
      return res.fold((f) => throw f, (d) => d);
    });
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref
      .watch(notificationsProvider)
      .maybeWhen(
        data: (list) => list.where((n) => !n.read).length,
        orElse: () => 0,
      );
});
