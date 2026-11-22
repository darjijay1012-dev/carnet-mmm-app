import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../domain/category_models.dart';
import '../providers/categories_providers.dart';

/// Best-effort glyph for a category by name (backend stores an icon string we
/// don't have a font map for yet).
IconData categoryIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('school')) return Icons.book_outlined;
  if (n.contains('office')) return Icons.description_outlined;
  if (n.contains('paper')) return Icons.article_outlined;
  if (n.contains('art')) return Icons.palette_outlined;
  if (n.contains('comput')) return Icons.memory_rounded;
  if (n.contains('book') || n.contains('diar')) return Icons.menu_book_outlined;
  if (n.contains('gift') || n.contains('pack')) {
    return Icons.card_giftcard_rounded;
  }
  if (n.contains('bulk') || n.contains('whole')) {
    return Icons.inventory_2_outlined;
  }
  if (n.contains('pen') || n.contains('pencil')) return Icons.edit_outlined;
  return Icons.category_outlined;
}

const _tintPalette = [
  AppColors.tintCream,
  AppColors.tintSky,
  AppColors.surface3,
  AppColors.tintRose,
  AppColors.tintLilac,
  AppColors.tintPeach,
  AppColors.tintMint,
  AppColors.tintSand,
];

Color categoryTint(String? tint, int index) {
  switch (tint) {
    case 'cream':
      return AppColors.tintCream;
    case 'mint':
      return AppColors.tintMint;
    case 'lilac':
      return AppColors.tintLilac;
    case 'sky':
      return AppColors.tintSky;
    case 'peach':
      return AppColors.tintPeach;
    case 'sage':
      return AppColors.tintSage;
    case 'sand':
      return AppColors.tintSand;
    case 'rose':
      return AppColors.tintRose;
  }
  return _tintPalette[index % _tintPalette.length];
}

/// Opens a category's products. Category browsing currently lands on the
/// (real, paginated) product listing filtered by category id.
void openCategory(BuildContext context, CategoryItem c) {
  context.push(
    '${AppRoutes.productListing}?category=${c.id}&title=${Uri.encodeComponent(c.name)}',
  );
}

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Categories', style: AppTextStyles.titleLg),
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        actions: [
          HhIconButton(
            key: const Key('categories_search_btn'),
            icon: Icons.search_rounded,
            onTap: () => context.push(AppRoutes.search),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: AsyncStateView<List<CategoryItem>>(
        value: categories,
        onRetry: () => ref.invalidate(categoriesListProvider),
        isEmpty: (d) => d.isEmpty,
        emptyIcon: Icons.category_outlined,
        emptyTitle: 'No categories yet',
        emptyMessage: 'Categories will appear here once the store adds them.',
        loading: (_) => const _CategoriesSkeleton(),
        data: (cats) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              'Shop across ${cats.length} categories',
              style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.92,
              ),
              itemCount: cats.length,
              itemBuilder: (_, i) => _CategoryCard(
                key: Key('categories_item_${i}_card'),
                category: cats[i],
                index: i,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryItem category;
  final int index;
  const _CategoryCard({
    super.key,
    required this.category,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: EdgeInsets.zero,
      onTap: () => openCategory(context, category),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 96,
            decoration: BoxDecoration(
              color: categoryTint(category.tint, index),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              categoryIcon(category.name),
              size: 42,
              color: AppColors.primary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${category.productCount} ${category.productCount == 1 ? 'product' : 'products'}',
                  style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesSkeleton extends StatelessWidget {
  const _CategoriesSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.92,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => const HhShimmerBox(
        height: double.infinity,
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
    );
  }
}
