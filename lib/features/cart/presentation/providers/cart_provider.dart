import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/models/product.dart';
import '../../../../core/network/api_failure.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/cart_repository.dart';
import '../../data/guest_cart_service.dart';
import '../../domain/cart_models.dart';

final guestCartServiceProvider = Provider<GuestCartService>((_) => GuestCartService());

/// Auth-aware cart notifier. Switches its source between the local Hive cart
/// (guest) and the backend cart (authenticated). On the auth transition from
/// guest → authenticated the local cart is merged into the server cart via
/// `POST /v1/cart/merge` and then cleared.
class CartNotifier extends AsyncNotifier<CartData> {
  CartRepository get _repo => ref.read(cartRepositoryProvider);
  GuestCartService get _guest => ref.read(guestCartServiceProvider);

  @override
  Future<CartData> build() async {
    final auth = ref.watch(authProvider);
    if (auth.isAuthenticated) {
      final res = await _repo.getCart();
      return res.fold((f) => throw f, (d) => d);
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
        state = AsyncData(data);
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
        thumbnail: product.imageUrl ??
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
    res.fold((_) {}, (d) => state = AsyncData(d));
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
      final variantId = parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null;
      await _guest.updateQty(productId, variantId, qty);
      final data = _guest.asCartData();
      state = AsyncData(data);
      return Right(data);
    }
    final res = await _repo.updateItem(itemId, qty);
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> remove(String itemId) async {
    if (ref.read(authProvider).isGuest) {
      final parts = itemId.split('|');
      final productId = parts.first;
      final variantId = parts.length > 1 && parts[1].isNotEmpty ? parts[1] : null;
      await _guest.remove(productId, variantId);
      final data = _guest.asCartData();
      state = AsyncData(data);
      return Right(data);
    }
    final res = await _repo.removeItem(itemId);
    res.fold((_) {}, (d) => state = AsyncData(d));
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
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> applyCoupon(String code) async {
    if (ref.read(authProvider).isGuest) {
      return const Left(UnknownFailure('Sign in to apply a coupon.'));
    }
    final res = await _repo.applyCoupon(code);
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<Either<Failure, CartData>> removeCoupon() async {
    if (ref.read(authProvider).isGuest) {
      return Right(state.value ?? CartData.empty());
    }
    final res = await _repo.removeCoupon();
    res.fold((_) {}, (d) => state = AsyncData(d));
    return res;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      if (ref.read(authProvider).isAuthenticated) {
        final res = await _repo.getCart();
        return res.fold((f) => throw f, (d) => d);
      }
      return _guest.asCartData();
    });
  }
}

final cartProvider =
    AsyncNotifierProvider<CartNotifier, CartData>(CartNotifier.new);

/// Number of items currently in the cart — handy for the home/profile badges.
final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).maybeWhen(
        data: (d) => d.itemCount,
        orElse: () => 0,
      );
});
