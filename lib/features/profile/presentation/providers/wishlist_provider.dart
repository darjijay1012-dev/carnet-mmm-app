import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/models/product.dart';
import '../../../../core/network/api_failure.dart';
import '../../data/wishlist_repository.dart';

class WishlistNotifier extends AsyncNotifier<List<Product>> {
  WishlistRepository get _repo => ref.read(wishlistRepositoryProvider);

  @override
  Future<List<Product>> build() async {
    final res = await _repo.list();
    return res.fold((f) => throw f, (d) => d);
  }

  Future<Either<Failure, Unit>> add(String productId) async {
    final res = await _repo.add(productId);
    if (res.isRight()) await refresh();
    return res;
  }

  Future<Either<Failure, Unit>> remove(String productId) async {
    final res = await _repo.remove(productId);
    if (res.isRight()) await refresh();
    return res;
  }

  Future<Either<Failure, Unit>> moveAllToCart() async {
    final res = await _repo.moveAllToCart();
    if (res.isRight()) await refresh();
    return res;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _repo.list();
      return res.fold((f) => throw f, (d) => d);
    });
  }
}

final wishlistProvider =
    AsyncNotifierProvider<WishlistNotifier, List<Product>>(
        WishlistNotifier.new);
