import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/network/api_failure.dart';
import '../../data/cart_repository.dart';
import '../../domain/cart_models.dart';

class CartNotifier extends AsyncNotifier<CartData> {
  CartRepository get _repo => ref.read(cartRepositoryProvider);

  @override
  Future<CartData> build() async {
    final res = await _repo.getCart();
    return res.fold((f) => throw f, (d) => d);
  }

  Future<Either<Failure, CartData>> addItem({
    required String productId,
    String? variantId,
    int qty = 1,
  }) async {
    final res = await _repo.addItem(
      productId: productId,
      variantId: variantId,
      qty: qty,
    );
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> updateQty(String itemId, int qty) async {
    final res = await _repo.updateItem(itemId, qty);
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> remove(String itemId) async {
    final res = await _repo.removeItem(itemId);
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> clearCart() async {
    final res = await _repo.clear();
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> applyCoupon(String code) async {
    final res = await _repo.applyCoupon(code);
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> removeCoupon() async {
    final res = await _repo.removeCoupon();
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _repo.getCart();
      return res.fold((f) => throw f, (d) => d);
    });
  }
}

final cartProvider =
    AsyncNotifierProvider<CartNotifier, CartData>(CartNotifier.new);

/// Number of items currently in the cart — handy for the tab badge.
final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).maybeWhen(
        data: (d) => d.itemCount,
        orElse: () => 0,
      );
});
