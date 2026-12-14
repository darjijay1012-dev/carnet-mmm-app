import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/reveal.dart';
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

/// Grid geometry shared by the loaded grid and its skeleton, so the shimmer
/// occupies exactly the space the cards will.
const double _gap = 14;
const double _cardInset = AppSpacing.sm;
const double _tileAspect = 0.74;
const double _labelBlock = 62;

double _tileHeight(double itemW) => (itemW - _cardInset * 2) * _tileAspect;
double _cardExtent(double itemW) =>
    _cardInset + _tileHeight(itemW) + _labelBlock;

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesListProvider);
    final count = categories.valueOrNull?.length;
    // A tab root: only offer a way back when something was pushed beneath it.
    final canPop = GoRouter.of(context).canPop();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        showBack: canPop,
        titleWidget: _Title(large: !canPop, count: count),
        actions: [
          Semantics(
            label: 'Search',
            button: true,
            child: HhIconButton(
              key: const Key('categories_search_btn'),
              icon: Icons.search_rounded,
              onTap: () => context.push(AppRoutes.search),
            ),
          ),
        ],
      ),
      body: AsyncStateView<List<CategoryItem>>(
        value: categories,
        onRetry: () => ref.invalidate(categoriesListProvider),
        isEmpty: (d) => d.isEmpty,
        emptyIcon: Icons.category_outlined,
        emptyTitle: 'No categories yet',
        emptyMessage: 'Categories will appear here once the store adds them.',
        loading: (_) => const _CategoryGrid(itemCount: 6),
        data: (cats) => RevealScope(
          child: _CategoryGrid(
            itemCount: cats.length,
            itemBuilder: (i) => Reveal(
              index: math.min(i, 8),
              child: _CategoryCard(
                key: Key('categories_item_${i}_card'),
                category: cats[i],
                index: i,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final bool large;
  final int? count;
  const _Title({required this.large, this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Categories',
          style: large ? AppTextStyles.displayMd : AppTextStyles.titleLg,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (count != null && count! > 0)
          Text(
            'Shop across $count ${count == 1 ? 'category' : 'categories'}',
            style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}

/// Two columns of category cards (more on wide screens). Without an
/// [itemBuilder] it draws the loading skeleton in the same geometry.
class _CategoryGrid extends StatelessWidget {
  final int itemCount;
  final Widget Function(int index)? itemBuilder;
  const _CategoryGrid({required this.itemCount, this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.gridColumns(context);
    // The floating dock sits over the bottom of tab screens.
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;
    return LayoutBuilder(
      builder: (context, c) {
        final itemW =
            (c.maxWidth - AppSpacing.gutter * 2 - _gap * (cols - 1)) / cols;
        return GridView.builder(
          physics: itemBuilder == null
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            bottom,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: _gap,
            mainAxisSpacing: _gap,
            mainAxisExtent: _cardExtent(itemW),
          ),
          itemCount: itemCount,
          itemBuilder: (_, i) =>
              itemBuilder?.call(i) ?? _CardSkeleton(itemW: itemW),
        );
      },
    );
  }
}

/// A white card holding a tinted tile with the category's line glyph, and
/// the name and product count beneath it.
class _CategoryCard extends StatelessWidget {
  final CategoryItem category;
  final int index;
  const _CategoryCard({super.key, required this.category, required this.index});

  @override
  Widget build(BuildContext context) {
    final count = category.productCount;
    return HhCard(
      padding: const EdgeInsets.all(_cardInset),
      onTap: () => openCategory(context, category),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: categoryTint(category.tint, index),
                // Inset by the card padding, so the corner steps down by it.
                borderRadius: BorderRadius.circular(AppRadius.xl - _cardInset),
              ),
              child: Center(
                child: Icon(
                  categoryIcon(category.name),
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          SizedBox(
            height: _labelBlock - _cardInset,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs,
                AppSpacing.md - 2,
                AppSpacing.xs,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: AppTextStyles.labelLg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count ${count == 1 ? 'product' : 'products'}',
                    style: AppTextStyles.bodySm,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  final double itemW;
  const _CardSkeleton({required this.itemW});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(_cardInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HhShimmerBox(
            height: _tileHeight(itemW),
            width: double.infinity,
            borderRadius: BorderRadius.circular(AppRadius.xl - _cardInset),
          ),
          const SizedBox(height: AppSpacing.md),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: HhShimmerBox(width: 92, height: 12),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: HhShimmerBox(width: 56, height: 10),
          ),
        ],
      ),
    );
  }
}
