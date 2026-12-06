import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_failure.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/orders_repository.dart';
import '../../domain/order_models.dart';

/// Tab filter for the orders list.
enum OrdersFilter { all, active, delivered, cancelled, returns }

extension OrdersFilterApi on OrdersFilter {
  String? get apiValue {
    switch (this) {
      case OrdersFilter.all:
        return null;
      case OrdersFilter.active:
        return 'active';
      case OrdersFilter.delivered:
        return 'delivered';
      case OrdersFilter.cancelled:
        return 'cancelled';
      case OrdersFilter.returns:
        return 'returns';
    }
  }
}

final ordersFilterProvider = StateProvider<OrdersFilter>((ref) {
  // A new account starts on the "All" tab, not the previous account's filter.
  ref.watch(sessionUserIdProvider);
  return OrdersFilter.all;
});

class OrdersListNotifier extends AsyncNotifier<OrderPage> {
  OrdersRepository get _repo => ref.read(ordersRepositoryProvider);

  @override
  Future<OrderPage> build() async {
    // Per-account data: rebuilt on sign-out / account switch (see
    // sessionUserIdProvider) instead of showing the previous account's orders.
    final userId = ref.watch(sessionUserIdProvider);
    final filter = ref.watch(ordersFilterProvider);
    if (userId == null) return const OrderPage(items: []);
    final res = await _repo.list(status: filter.apiValue);
    return res.fold((f) => throw f, (d) => d);
  }

  bool _loadingMore = false;

  Future<void> loadMore() async {
    // The loader row calls this on every rebuild; one request at a time.
    if (_loadingMore) return;
    final current = state.valueOrNull;
    if (current == null || !current.hasMore) return;
    final filter = ref.read(ordersFilterProvider);
    _loadingMore = true;
    final res = await _repo.list(
      status: filter.apiValue,
      cursor: current.cursor,
    );
    _loadingMore = false;
    // Discard the page if the tab changed or the list reloaded meanwhile.
    if (ref.read(ordersFilterProvider) != filter ||
        !identical(state.valueOrNull, current)) {
      return;
    }
    res.fold(
      (_) {},
      (page) => state = AsyncData(
        OrderPage(
          items: [...current.items, ...page.items],
          cursor: page.cursor,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final filter = ref.read(ordersFilterProvider);
      final res = await _repo.list(status: filter.apiValue);
      return res.fold((f) => throw f, (d) => d);
    });
  }

  /// Re-fetch in the background without a loading state, keeping what is on
  /// screen if the request fails. Used when My Orders is opened, so a status
  /// the store changed meanwhile (admin cancel, refund, dispatch) shows up
  /// without a pull-to-refresh.
  Future<void> revalidate() async {
    if (state.isLoading) return;
    final filter = ref.read(ordersFilterProvider);
    final res = await _repo.list(status: filter.apiValue);
    res.fold((_) {}, (d) => state = AsyncData(d));
  }
}

final ordersListProvider = AsyncNotifierProvider<OrdersListNotifier, OrderPage>(
  OrdersListNotifier.new,
);

/// Family-level cache so each route fetches the right order.
class OrderDetailNotifier extends FamilyAsyncNotifier<OrderDetail, String> {
  @override
  Future<OrderDetail> build(String orderId) async {
    // Cached per order id, so it must also be dropped when the account
    // changes — otherwise a cached order outlives the session that fetched it.
    if (ref.watch(sessionUserIdProvider) == null) {
      throw const UnauthorizedFailure('Sign in to view this order.');
    }
    final res = await ref.read(ordersRepositoryProvider).detail(orderId);
    return res.fold((f) => throw f, (d) => d);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await ref.read(ordersRepositoryProvider).detail(arg);
      return res.fold((f) => throw f, (d) => d);
    });
  }
}

final orderDetailProvider =
    AsyncNotifierProviderFamily<OrderDetailNotifier, OrderDetail, String>(
      OrderDetailNotifier.new,
    );

/// Polls order detail every 5s while a screen subscribes to it.
/// Used by Order Detail, Order Tracking, and Order Confirmation screens.
class OrderDetailPollingNotifier
    extends AutoDisposeFamilyAsyncNotifier<OrderDetail, String> {
  Timer? _timer;

  @override
  Future<OrderDetail> build(String orderId) async {
    ref.onDispose(() => _timer?.cancel());
    if (ref.watch(sessionUserIdProvider) == null) {
      throw const UnauthorizedFailure('Sign in to view this order.');
    }
    _scheduleNext(orderId);
    final res = await ref.read(ordersRepositoryProvider).detail(orderId);
    return res.fold((f) => throw f, (d) => d);
  }

  void _scheduleNext(String orderId) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final res = await ref.read(ordersRepositoryProvider).detail(orderId);
      res.fold((_) {}, (data) {
        // Only emit if the data actually changed; cheap noop check.
        // Timeline is normalized to a fixed length, so compare how many
        // steps are done rather than the list length.
        final current = state.valueOrNull;
        int doneCount(OrderDetail o) => o.timeline.where((s) => s.done).length;
        // Also the return: approving / refunding it changes none of the
        // fields above, so an open screen kept saying "reviewing your
        // request" until it was reopened.
        if (current == null ||
            current.status != data.status ||
            current.awb != data.awb ||
            current.expectedDelivery != data.expectedDelivery ||
            current.returnRequest?.status != data.returnRequest?.status ||
            current.returnRequest?.pickup?.awb != data.returnRequest?.pickup?.awb ||
            doneCount(current) != doneCount(data)) {
          state = AsyncData(data);
        }
      });
    });
  }
}

final orderDetailPollingProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      OrderDetailPollingNotifier,
      OrderDetail,
      String
    >(OrderDetailPollingNotifier.new);
