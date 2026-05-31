import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/app_config_repository.dart';
import '../../domain/app_config_models.dart';

class AppConfigNotifier extends AsyncNotifier<AppConfigData> {
  @override
  Future<AppConfigData> build() async {
    final res = await ref.read(appConfigRepositoryProvider).fetchConfig();
    return res.fold((f) => throw f, (data) => data);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await ref.read(appConfigRepositoryProvider).fetchConfig();
      return res.fold((f) => throw f, (data) => data);
    });
  }
}

final appConfigProvider =
    AsyncNotifierProvider<AppConfigNotifier, AppConfigData>(
        AppConfigNotifier.new);

class PincodeLookupNotifier
    extends AutoDisposeFamilyAsyncNotifier<PincodeLookup, String> {
  @override
  Future<PincodeLookup> build(String pincode) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
      throw const UnknownPincodeFailure();
    }
    final res =
        await ref.read(appConfigRepositoryProvider).lookupPincode(pincode);
    return res.fold((f) => throw f, (data) => data);
  }
}

final pincodeLookupProvider = AutoDisposeAsyncNotifierProviderFamily<
    PincodeLookupNotifier, PincodeLookup, String>(PincodeLookupNotifier.new);

class UnknownPincodeFailure implements Exception {
  const UnknownPincodeFailure();
  @override
  String toString() => 'Pincode must be exactly 6 digits.';
}
