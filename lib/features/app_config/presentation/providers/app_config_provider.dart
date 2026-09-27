import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cart/data/guest_cart_service.dart';
import '../../data/app_config_repository.dart';
import '../../domain/app_config_models.dart';

class AppConfigNotifier extends AsyncNotifier<AppConfigData> {
  @override
  Future<AppConfigData> build() => _load();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<AppConfigData> _load() async {
    final res = await ref.read(appConfigRepositoryProvider).fetchConfig();
    final data = res.fold((f) => throw f, (data) => data);
    // Keep the guest cart's delivery estimate on the admin's Shipping settings.
    GuestCartService.applyPricing(
      deliveryFee: data.limits.deliveryFee,
      freeDeliveryAbove: data.limits.freeDeliveryAbove,
      chargeMode: data.limits.deliveryChargeMode,
      ratePerKgInState: data.limits.ratePerKgInState,
      weightSlabKg: data.limits.weightSlabKg,
      defaultProductWeightKg: data.limits.defaultProductWeightKg,
    );
    return data;
  }
}

final appConfigProvider =
    AsyncNotifierProvider<AppConfigNotifier, AppConfigData>(
      AppConfigNotifier.new,
    );

class PincodeLookupNotifier
    extends AutoDisposeFamilyAsyncNotifier<PincodeLookup, String> {
  @override
  Future<PincodeLookup> build(String pincode) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
      throw const UnknownPincodeFailure();
    }
    final res = await ref
        .read(appConfigRepositoryProvider)
        .lookupPincode(pincode);
    return res.fold((f) => throw f, (data) => data);
  }
}

final pincodeLookupProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      PincodeLookupNotifier,
      PincodeLookup,
      String
    >(PincodeLookupNotifier.new);

class UnknownPincodeFailure implements Exception {
  const UnknownPincodeFailure();
  @override
  String toString() => 'Pincode must be exactly 6 digits.';
}
