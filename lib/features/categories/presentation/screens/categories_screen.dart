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
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_tab_scaffold.dart';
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

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesListProvider);
    final cats = categories.valueOrNull;
    final products = cats?.fold<int>(0, (a, c) => a + c.productCount);
    // A tab root: only offer a way back when something was pushed beneath it.
    final canPop = GoRouter.of(context).canPop();
    return HhTabScaffold(
      title: 'Categories',
      subtitle: cats == null || cats.isEmpty
          ? 'Everything for school, office and art'
          : '${cats.length} sections · $products products',
      showBack: canPop,
      actions: [
        GlassIconButton(
          key: const Key('categories_search_btn'),
          icon: Icons.search_rounded,
          tone: GlassTone.onNavy,
          size: 40,
          semanticLabel: 'Search',
          onTap: () => context.push(AppRoutes.search),
        ),
      ],
      body: AsyncStateView<List<CategoryItem>>(
        value: categories,
        onRetry: () => ref.invalidate(categoriesListProvider),
        isEmpty: (d) => d.isEmpty,
        emptyIcon: Icons.category_outlined,
        emptyTitle: 'No categories yet',
        emptyMessage: 'Categories will appear here once the store adds them.',
        loading: (_) => const _Contents(itemCount: 7),
        data: (cats) => RevealScope(
          child: _Contents(
            itemCount: cats.length,
            itemBuilder: (i) => Reveal(
              index: math.min(i, 8),
              child: _ContentsEntry(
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

/// The catalogue as a notebook's contents page: numbered entries in the
/// margin, a brass margin rule, ruled lines between entries and a dotted
/// leader out to each section's size. Without an [itemBuilder] it draws the
/// loading skeleton in the same geometry.
class _Contents extends StatelessWidget {
  final int itemCount;
  final Widget Function(int index)? itemBuilder;
  const _Contents({required this.itemCount, this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    // The floating dock sits over the bottom of tab screens.
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;
    final wide = !Responsive.isMobile(context);
    return ListView.builder(
      physics: itemBuilder == null
          ? const NeverScrollableScrollPhysics()
          : const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
      padding: EdgeInsets.fromLTRB(
        wide ? AppSpacing.huge : AppSpacing.gutter,
        AppSpacing.xl,
        wide ? AppSpacing.huge : AppSpacing.gutter,
        bottom,
      ),
      itemCount: itemCount + 1,
      itemBuilder: (_, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 2, bottom: AppSpacing.sm),
            child: Text(
              'CONTENTS',
              style: AppTextStyles.eyebrow.copyWith(letterSpacing: 1.6),
            ),
          );
        }
        return itemBuilder?.call(i - 1) ?? const _EntrySkeleton();
      },
    );
  }
}

/// Width of the margin column holding the entry number.
const double _marginW = 40;

class _ContentsEntry extends StatelessWidget {
  final CategoryItem category;
  final int index;
  const _ContentsEntry({
    super.key,
    required this.category,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final count = category.productCount;
    final subs = category.subcategories.map((s) => s.name).take(4).join(' · ');
    return Semantics(
      button: true,
      label: '${category.name}, $count products',
      child: PressableScale(
        pressedScale: 0.985,
        onTap: () => openCategory(context, category),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0x141C2951))),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _marginW,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 19),
                    child: Text(
                      (index + 1).toString().padLeft(2, '0'),
                      style: AppTextStyles.serifItalic(
                        AppTextStyles.displayLg.copyWith(
                          fontSize: 17,
                          color: AppColors.accentDark,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ),
                // The margin rule.
                Container(
                  width: 1.2,
                  color: AppColors.accent.withValues(alpha: 0.45),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: _NameWithLeader(name: category.name),
                            ),
                            Text(
                              '$count',
                              style: AppTextStyles.priceMd.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                        if (subs.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subs,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The entry name followed by a dotted leader that fills the rest of the
/// line, as in a printed contents page. The dots run the full width behind
/// the name, which sits on a paper-coloured backing; so the name always gets
/// the room it needs, with no text measuring (which would go stale when the
/// web font finishes loading).
class _NameWithLeader extends StatelessWidget {
  final String name;
  const _NameWithLeader({required this.name});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomLeft,
      children: [
        const Positioned(left: 0, right: 0, bottom: 0, child: _Leader()),
        ColoredBox(
          color: AppColors.background,
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMd.copyWith(
                fontSize: 16.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The dotted leader between an entry's name and its count.
class _Leader extends StatelessWidget {
  const _Leader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 5),
    child: CustomPaint(
      size: const Size(double.infinity, 2),
      painter: const _DotsPainter(),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = AppColors.textTertiary.withValues(alpha: 0.6);
    for (var x = 1.0; x < size.width; x += 5) {
      canvas.drawCircle(Offset(x, size.height / 2), 0.9, p);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => false;
}

class _EntrySkeleton extends StatelessWidget {
  const _EntrySkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x141C2951))),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: _marginW,
            child: HhShimmerBox(width: 20, height: 14),
          ),
          Container(width: 1.2, color: AppColors.accent.withValues(alpha: 0.3)),
          const SizedBox(width: AppSpacing.lg),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HhShimmerBox(width: 130, height: 14),
                SizedBox(height: 8),
                HhShimmerBox(width: 190, height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
