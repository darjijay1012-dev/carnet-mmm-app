import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/reveal.dart';
import '../../../products/presentation/providers/products_providers.dart';

class SubCategoryScreen extends ConsumerStatefulWidget {
  const SubCategoryScreen({super.key});
  @override
  ConsumerState<SubCategoryScreen> createState() => _SubCategoryScreenState();
}

class _SubCategoryScreenState extends ConsumerState<SubCategoryScreen> {
  String _active = 'All';
  static const _tabs = [
    'All',
    'Notebooks',
    'Pens',
    'Pencils',
    'Erasers',
    'Geometry',
  ];

  String? _countLabel(ProductListState? s) {
    if (s == null) return null;
    final n = s.items.length;
    final noun = n == 1 && !s.hasMore ? 'product' : 'products';
    final where = _active == 'All' ? '' : ' in $_active';
    return '$n${s.hasMore ? '+' : ''} $noun$where';
  }

  @override
  Widget build(BuildContext context) {
    final provider = productListControllerProvider(
      subcategory: _active == 'All' ? null : _active,
    );
    final state = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: HhAppBar(
        title: 'School Stationery',
        subtitle: _countLabel(state.valueOrNull),
        actions: [
          Semantics(
            label: 'Search',
            button: true,
            child: HhIconButton(
              key: const Key('sub_category_search_btn'),
              icon: Icons.search_rounded,
              onTap: () => context.push(AppRoutes.search),
            ),
          ),
          Semantics(
            label: 'Filter',
            button: true,
            child: HhIconButton(
              key: const Key('sub_category_filter_btn'),
              icon: Icons.tune_rounded,
              onTap: () => _showFilter(context),
            ),
          ),
        ],
        bottomHeight: 52,
        bottom: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            2,
            AppSpacing.gutter,
            AppSpacing.md + 2,
          ),
          itemCount: _tabs.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (_, i) => HhChip(
            key: Key('sub_category_tab_${i}_chip'),
            label: _tabs[i],
            variant: _tabs[i] == _active
                ? HhChipVariant.active
                : HhChipVariant.outline,
            onTap: () => setState(() => _active = _tabs[i]),
          ),
        ),
      ),
      body: AsyncStateView<ProductListState>(
        value: state,
        onRetry: () => ref.invalidate(provider),
        isEmpty: (s) => s.items.isEmpty,
        emptyIcon: Icons.inventory_2_outlined,
        emptyTitle: 'No products found',
        emptyMessage:
            'No products in ${_active == 'All' ? 'this category' : _active} yet.',
        loading: (_) => const _ProductGrid(itemCount: 6),
        data: (s) => RevealScope(
          // A fresh scope per tab, so switching cascades the new grid in.
          key: ValueKey(_active),
          child: _ProductGrid(
            itemCount: s.items.length,
            itemBuilder: (i) {
              final p = s.items[i];
              return Reveal(
                index: math.min(i, 8),
                child: ProductCard(
                  product: p,
                  onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterSheet(),
    );
  }
}

/// Product grid sized so each photo stays square: the card's extent is its
/// width plus the fixed details block under the photo. Without an
/// [itemBuilder] it draws the loading skeleton in the same geometry.
class _ProductGrid extends StatelessWidget {
  final int itemCount;
  final Widget Function(int index)? itemBuilder;
  const _ProductGrid({required this.itemCount, this.itemBuilder});

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.gridColumns(context);
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 14.0;
        final itemW =
            (c.maxWidth - AppSpacing.gutter * 2 - gap * (cols - 1)) / cols;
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
            crossAxisSpacing: gap,
            mainAxisSpacing: AppSpacing.lg,
            mainAxisExtent: itemW + 112,
          ),
          itemCount: itemCount,
          itemBuilder: (_, i) =>
              itemBuilder?.call(i) ?? _ProductCardSkeleton(size: itemW),
        );
      },
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  final double size;
  const _ProductCardSkeleton({required this.size});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HhShimmerBox(
          width: size,
          height: size,
          borderRadius: BorderRadius.circular(AppRadius.lg + 2),
        ),
        const SizedBox(height: 12),
        const HhShimmerBox(width: 60, height: 10),
        const SizedBox(height: 8),
        const HhShimmerBox(width: double.infinity, height: 12),
        const SizedBox(height: 10),
        const HhShimmerBox(width: 70, height: 16),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter sheet
// ─────────────────────────────────────────────────────────────────────────────

/// Filters for a product list: category, price range, brand and rating, with
/// "Reset" and "Show results" pinned to the bottom of the sheet.
///
/// Draws its own white, rounded surface, so show it with a transparent
/// `backgroundColor` and `isScrollControlled: true`.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});
  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  final Set<String> _cats = {'School Stationery', 'Art & Craft'};
  final Set<String> _brands = {'Classmate', 'Reynolds'};
  RangeValues _price = const RangeValues(100, 800);
  String _rating = '4★ & above';

  static const _categories = [
    'School Stationery',
    'Office Supplies',
    'Paper Products',
    'Art & Craft',
    'Books & Diaries',
    'Gift & Packaging',
  ];
  static const _brandOptions = [
    'Classmate',
    'Camlin',
    'Reynolds',
    'Faber-Castell',
  ];

  /// Rating options: the stored value, and how the chip reads.
  static const _ratings = [
    ('4★ & above', '4 & above'),
    ('3★ & above', '3 & above'),
    ('All', 'All'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollController) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
          ),
          child: Column(
            children: [
              const SheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  AppSpacing.md,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Filters', style: AppTextStyles.titleLg),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.xs,
                    AppSpacing.gutter,
                    AppSpacing.xxl,
                  ),
                  children: [
                    const _GroupTitle('Category'),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final c in _categories)
                          HhChip(
                            label: c,
                            variant: _cats.contains(c)
                                ? HhChipVariant.active
                                : HhChipVariant.outline,
                            onTap: () => setState(() {
                              _cats.contains(c)
                                  ? _cats.remove(c)
                                  : _cats.add(c);
                            }),
                          ),
                      ],
                    ),
                    const _GroupDivider(),
                    _GroupTitle(
                      'Price range',
                      trailing: Text(
                        '${CurrencyFormatter.format(_price.start)} – '
                        '${CurrencyFormatter.format(_price.end)}',
                        style: AppTextStyles.priceMd.copyWith(fontSize: 14),
                      ),
                    ),
                    SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 4,
                        activeTrackColor: AppColors.primary,
                        inactiveTrackColor: AppColors.surfaceVariant,
                        thumbColor: AppColors.primary,
                        overlayColor: AppColors.primary.withValues(alpha: 0.1),
                        rangeThumbShape: const RoundRangeSliderThumbShape(
                          enabledThumbRadius: 11,
                          elevation: 2,
                          pressedElevation: 4,
                        ),
                        rangeTrackShape:
                            const RoundedRectRangeSliderTrackShape(),
                      ),
                      child: RangeSlider(
                        key: const Key('filter_price_range_slider'),
                        min: 0,
                        max: 5000,
                        divisions: 100,
                        values: _price,
                        onChanged: (v) => setState(() => _price = v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            CurrencyFormatter.format(0),
                            style: AppTextStyles.bodySm,
                          ),
                          Text(
                            CurrencyFormatter.format(5000),
                            style: AppTextStyles.bodySm,
                          ),
                        ],
                      ),
                    ),
                    const _GroupDivider(),
                    const _GroupTitle('Brand'),
                    for (var i = 0; i < _brandOptions.length; i++)
                      _CheckRow(
                        label: _brandOptions[i],
                        checked: _brands.contains(_brandOptions[i]),
                        divider: i < _brandOptions.length - 1,
                        onTap: () => setState(() {
                          final b = _brandOptions[i];
                          _brands.contains(b)
                              ? _brands.remove(b)
                              : _brands.add(b);
                        }),
                      ),
                    const _GroupDivider(),
                    const _GroupTitle('Rating'),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final (value, label) in _ratings)
                          HhChip(
                            label: label,
                            leadingIcon: value == 'All'
                                ? null
                                : Icons.star_rounded,
                            variant: _rating == value
                                ? HhChipVariant.active
                                : HhChipVariant.outline,
                            onTap: () => setState(() => _rating = value),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.divider)),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.md,
                    AppSpacing.gutter,
                    AppSpacing.md + bottomInset,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Reset',
                          variant: AppButtonVariant.ghost,
                          onTap: () => setState(() {
                            _cats.clear();
                            _brands.clear();
                            _price = const RangeValues(0, 5000);
                          }),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          key: const Key('filter_show_results_btn'),
                          label: 'Show results',
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GroupTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _GroupTitle(this.title, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.titleMd.copyWith(fontSize: 15),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Divider(height: 1),
  );
}

/// A selectable row with a square navy check box.
class _CheckRow extends StatelessWidget {
  final String label;
  final bool checked;
  final bool divider;
  final VoidCallback onTap;
  const _CheckRow({
    required this.label,
    required this.checked,
    required this.onTap,
    this.divider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: checked,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            border: divider
                ? const Border(bottom: BorderSide(color: AppColors.divider))
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(
                    fontWeight: checked ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.emphasized,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: checked ? AppColors.primary : AppColors.surface,
                  border: Border.all(
                    color: checked ? AppColors.primary : AppColors.stroke,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: checked
                      ? const Icon(
                          Icons.check_rounded,
                          key: ValueKey('on'),
                          size: 15,
                          color: AppColors.textOnPrimary,
                        )
                      : const SizedBox.shrink(key: ValueKey('off')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
