import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/models/product.dart';
import '../../../../core/network/api_failure.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/cart_repository.dart';
import '../../data/guest_cart_service.dart';
import '../../domain/cart_models.dart';

final guestCartServiceProvider = Provider<GuestCartService>(
  (_) => GuestCartService(),
);

/// The most recent "your coupon was removed" message, kept until the customer
/// dismisses it or applies another coupon. The server reports a dropped coupon
/// only once — on the response in which it stopped qualifying — so the cart
/// screen reads it from here rather than from the latest [CartData].
final couponNoticeProvider = StateProvider<CouponNotice?>((ref) {
  ref.watch(sessionUserIdProvider);
  return null;
});

/// Auth-aware cart notifier. Switches its source between the local Hive cart
/// (guest) and the backend cart (authenticated). On the auth transition from
/// guest → authenticated the local cart is merged into the server cart via
/// `POST /v1/cart/merge` and then cleared.
class CartNotifier extends AsyncNotifier<CartData> {
  CartRepository get _repo => ref.read(cartRepositoryProvider);
  GuestCartService get _guest => ref.read(guestCartServiceProvider);

  @override
  Future<CartData> build() async {
    // Keyed on the account id rather than the whole auth state: the cart must
    // reload on sign-in / sign-out / account switch, but not every time the
    // auth screens update their in-progress email or code session.
    final userId = ref.watch(sessionUserIdProvider);
    if (userId != null) {
      final res = await _repo.getCart();
      return res.fold((f) => throw f, _track);
    }
    return _guest.asCartData();
  }

  /// Called by [AuthInterceptSheet] after a successful sign-in: pushes the
  /// guest cart up to the server, clears the local store, then reloads.
  Future<Either<Failure, CartData>> mergeFromGuest() async {
    final payload = _guest.toMergePayload();
    if (payload.isEmpty) {
      await refresh();
      return Right(state.value ?? CartData.empty());
    }
    final res = await _repo.merge(payload);
    return res.fold(
      (f) async {
        return Left(f);
      },
      (data) async {
        await _guest.clear();
        _apply(data);
        // The sign-in that preceded this merge also rebuilt the cart, and that
        // fetch may still be in flight with the pre-merge contents. Rebuilding
        // now discards it, so a stale response can't overwrite the merge.
        ref.invalidateSelf();
        return Right(data);
      },
    );
  }

  Future<Either<Failure, CartData>> addGuestItem(GuestCartItem item) async {
    await _guest.add(item);
    final data = _guest.asCartData();
    state = AsyncData(data);
    return Right(data);
  }

  /// Adds [product] to the cart, routing to the server cart when the user is
  /// authenticated or the local Hive guest cart otherwise. This is the single
  /// entry point every "Add to Cart" / quick-add button should call.
  ///
  /// [variantId]/[variantLabel] describe a chosen variant (optional).
  /// [unitPrice] overrides the product sale price for the guest-cart estimate
  /// (e.g. a variant's own price); the server recomputes the authoritative
  /// price for authenticated carts.
  Future<Either<Failure, CartData>> addProduct(
    Product product, {
    String? variantId,
    String? variantLabel,
    num? unitPrice,
    int qty = 1,
  }) async {
    if (ref.read(authProvider).isAuthenticated) {
      return addItem(productId: product.id, variantId: variantId, qty: qty);
    }
    return addGuestItem(
      GuestCartItem(
        productId: product.id,
        variantId: variantId,
        name: product.name,
        brand: product.brand,
        variantLabel: variantLabel,
        thumbnail:
            product.imageUrl ??
            (product.images.isNotEmpty ? product.images.first : null),
        unitPrice: unitPrice ?? product.salePrice,
        mrp: product.mrp,
        qty: qty,
        weightKg: product.weightKg,
      ),
    );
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
    res.fold((_) {}, _apply);
    return res;
  }

  Future<Either<Failure, CartData>> updateQty(String itemId, int qty) async {
    if (ref.read(authProvider).isGuest) {
      // For guest carts `itemId` is `${productId}|${variantId}` (see
      // GuestCartService.asCartData). Decode it before mutating. `|` is used
      // rather than `_` because product/variant ids are ULID-prefixed
      // (e.g. `p_01H8...`) and already contain underscores.
      final parts = itemId.split('|');
      final productId = parts.first;
      final variantId = parts.length > 1 && parts[1].isNotEmpty
          ? parts[1]
          : null;
      await _guest.updateQty(productId, variantId, qty);
      final data = _guest.asCartData();
      state = AsyncData(data);
      return Right(data);
    }
    final res = await _repo.updateItem(itemId, qty);
    res.fold((_) {}, _apply);
    return res;
  }

  Future<Either<Failure, CartData>> remove(String itemId) async {
    if (ref.read(authProvider).isGuest) {
      final parts = itemId.split('|');
      final productId = parts.first;
      final variantId = parts.length > 1 && parts[1].isNotEmpty
          ? parts[1]
          : null;
      await _guest.remove(productId, variantId);
      final data = _guest.asCartData();
      state = AsyncData(data);
      return Right(data);
    }
    final res = await _repo.removeItem(itemId);
    res.fold((_) {}, _apply);
    return res;
  }

  Future<Either<Failure, CartData>> clearCart() async {
    if (ref.read(authProvider).isGuest) {
      await _guest.clear();
      const empty = CartData(
        summary: CartSummary(subtotal: 0, delivery: 0, discount: 0, total: 0),
      );
      state = const AsyncData(empty);
      return const Right(empty);
    }
    final res = await _repo.clear();
    res.fold((_) {}, _apply);
    return res;
  }

  Future<Either<Failure, CartData>> applyCoupon(String code) async {
    if (ref.read(authProvider).isGuest) {
      return const Left(UnknownFailure('Sign in to apply a coupon.'));
    }
    final res = await _repo.applyCoupon(code);
    res.fold((_) {}, (d) {
      dismissCouponNotice();
      _apply(d);
    });
    return res;
  }

  Future<Either<Failure, CartData>> removeCoupon() async {
    if (ref.read(authProvider).isGuest) {
      return Right(state.value ?? CartData.empty());
    }
    final res = await _repo.removeCoupon();
    res.fold((_) {}, (d) {
      dismissCouponNotice();
      _apply(d);
    });
    return res;
  }

  void dismissCouponNotice() =>
      ref.read(couponNoticeProvider.notifier).state = null;

  /// Records a coupon the server just dropped (see [couponNoticeProvider]).
  CartData _track(CartData data) {
    final notice = data.summary.couponNotice;
    if (notice != null) {
      ref.read(couponNoticeProvider.notifier).state = notice;
    }
    return data;
  }

  void _apply(CartData data) => state = AsyncData(_track(data));

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      if (ref.read(authProvider).isAuthenticated) {
        final res = await _repo.getCart();
        return res.fold((f) => throw f, _track);
      }
      return _guest.asCartData();
    });
  }
}

final cartProvider = AsyncNotifierProvider<CartNotifier, CartData>(
  CartNotifier.new,
);

/// Number of items currently in the cart — handy for the home/profile badges.
final cartItemCountProvider = Provider<int>((ref) {
  return ref
      .watch(cartProvider)
      .maybeWhen(data: (d) => d.itemCount, orElse: () => 0);
});
