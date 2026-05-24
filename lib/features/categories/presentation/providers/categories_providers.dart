import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/categories_repository.dart';
import '../../domain/category_models.dart';

part 'categories_providers.g.dart';

@riverpod
CategoriesRepository categoriesRepository(CategoriesRepositoryRef ref) =>
    CategoriesRepository(ref.watch(dioProvider));

@riverpod
Future<List<CategoryItem>> categoriesList(CategoriesListRef ref) async {
  final res = await ref.watch(categoriesRepositoryProvider).listCategories();
  return res.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<CategoryItem> categoryDetail(CategoryDetailRef ref, String slug) async {
  final res =
      await ref.watch(categoriesRepositoryProvider).getCategoryBySlug(slug);
  return res.fold((failure) => throw failure, (data) => data);
}
