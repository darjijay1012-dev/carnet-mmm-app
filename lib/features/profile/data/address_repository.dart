import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/network_providers.dart';
import '../domain/address_models.dart';

class AddressRepository {
  final Dio _dio;
  AddressRepository(this._dio);

  Future<Either<Failure, List<Address>>> list() async {
    try {
      final resp = await _dio.get<dynamic>(ApiEndpoints.addresses);
      final data = resp.data;
      final list = data is Map ? (data['data'] as List?) ?? const [] : (data as List? ?? const []);
      return Right(list
          .map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList());
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Address>> create(AddressDraft draft) async {
    try {
      final resp = await _dio.post<dynamic>(
        ApiEndpoints.addresses,
        data: draft.toJson(),
      );
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      return Right(Address.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Address>> update(String id, AddressDraft draft) async {
    try {
      final resp = await _dio.put<dynamic>(
        ApiEndpoints.addressById(id),
        data: draft.toJson(),
      );
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      return Right(Address.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Unit>> remove(String id) async {
    try {
      await _dio.delete<dynamic>(ApiEndpoints.addressById(id));
      return const Right(unit);
    } catch (e) {
      return Left(mapError(e));
    }
  }

  Future<Either<Failure, Address>> setDefault(String id) async {
    try {
      final resp = await _dio.post<dynamic>(ApiEndpoints.addressSetDefault(id));
      final data = resp.data is Map && (resp.data as Map).containsKey('data')
          ? (resp.data as Map)['data'] as Map<String, dynamic>
          : resp.data as Map<String, dynamic>;
      return Right(Address.fromJson(data));
    } catch (e) {
      return Left(mapError(e));
    }
  }
}

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(ref.watch(dioProvider));
});
