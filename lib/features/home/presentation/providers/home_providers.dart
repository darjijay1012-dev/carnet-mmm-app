import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/home_repository.dart';
import '../../domain/home_banner.dart';

part 'home_providers.g.dart';

@riverpod
HomeRepository homeRepository(HomeRepositoryRef ref) =>
    HomeRepository(ref.watch(dioProvider));

@riverpod
Future<HomeBanners> homeBanners(HomeBannersRef ref) async {
  final res = await ref.watch(homeRepositoryProvider).getBanners();
  return res.fold((failure) => throw failure, (data) => data);
}
