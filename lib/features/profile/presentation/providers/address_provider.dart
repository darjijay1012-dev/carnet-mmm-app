import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/network/api_failure.dart';
import '../../data/address_repository.dart';
import '../../domain/address_models.dart';

class AddressesNotifier extends AsyncNotifier<List<Address>> {
  AddressRepository get _repo => ref.read(addressRepositoryProvider);

  @override
  Future<List<Address>> build() async {
    final res = await _repo.list();
    return res.fold((f) => throw f, (d) => d);
  }

  Future<Either<Failure, Address>> add(AddressDraft draft) async {
    final res = await _repo.create(draft);
    if (res.isRight()) await refresh();
    return res;
  }

  Future<Either<Failure, Address>> edit(String id, AddressDraft draft) async {
    final res = await _repo.update(id, draft);
    if (res.isRight()) await refresh();
    return res;
  }

  Future<Either<Failure, Unit>> remove(String id) async {
    final res = await _repo.remove(id);
    if (res.isRight()) await refresh();
    return res;
  }

  Future<Either<Failure, Address>> setDefault(String id) async {
    final res = await _repo.setDefault(id);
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

final addressesProvider =
    AsyncNotifierProvider<AddressesNotifier, List<Address>>(
        AddressesNotifier.new);
