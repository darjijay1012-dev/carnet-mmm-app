import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/product_card.dart';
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
  @override
  Widget build(BuildContext context) {
    final provider = productListControllerProvider(
      subcategory: _active == 'All' ? null : _active,
    );
    final state = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: Text(
          'School Stationery',
          style: AppTextStyles.labelLg.copyWith(fontSize: 14),
        ),
        actions: [
          HhIconButton(
            key: const Key('sub_category_search_btn'),
            icon: Icons.search_rounded,
            onTap: () => context.push(AppRoutes.search),
          ),
          HhIconButton(
            key: const Key('sub_category_filter_btn'),
            icon: Icons.tune_rounded,
            onTap: () => _showFilter(context),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: _tabs.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, i) => HhChip(
                  key: Key('sub_category_tab_${i}_chip'),
                  label: _tabs[i],
                  variant: _tabs[i] == _active
                      ? HhChipVariant.gold
                      : HhChipVariant.outline,
                  height: 34,
                  onTap: () => setState(() => _active = _tabs[i]),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            '${state.valueOrNull?.items.length ?? 0}${(state.valueOrNull?.hasMore ?? false) ? '+' : ''}',
                        style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                      ),
                      TextSpan(
                        text: ' ${_active == 'All' ? 'Products' : _active}',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  key: const Key('sub_category_sort_btn'),
                  children: [
                    Text(
                      'Sort',
                      style: AppTextStyles.labelMd.copyWith(
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                    ),
                    const Icon(
                      Icons.expand_more_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncStateView<ProductListState>(
              value: state,
              onRetry: () => ref.invalidate(provider),
              isEmpty: (s) => s.items.isEmpty,
              emptyIcon: Icons.inventory_2_outlined,
              emptyTitle: 'No products found',
              emptyMessage:
                  'No products in ${_active == 'All' ? 'this category' : _active} yet.',
              loading: (_) => _gridSkeleton(),
              data: (s) => GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.62,
                ),
                itemCount: s.items.length,
                itemBuilder: (_, i) {
                  final p = s.items[i];
                  return ProductCard(
                    product: p,
                    onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gridSkeleton() => GridView.builder(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.62,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => const HhShimmerBox(
          height: double.infinity,
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        ),
      );

  void _showFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FilterSheet(),
    );
  }
}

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
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.stroke,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Text('Filters', style: AppTextStyles.titleLg),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() {
                        _cats.clear();
                        _brands.clear();
                        _price = const RangeValues(0, 5000);
                      }),
                      child: Text(
                        'Reset All',
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.accent,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  children: [
                    _section('Category'),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final c in [
                          'School Stationery',
                          'Office Supplies',
                          'Paper Products',
                          'Art & Craft',
                          'Books & Diaries',
                          'Gift & Packaging',
                        ])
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
                    const SizedBox(height: AppSpacing.xxl),
                    Row(
                      children: [
                        Text('Price Range', style: _h),
                        const Spacer(),
                        HhChip(
                          label:
                              '₹${_price.start.toInt()} – ₹${_price.end.toInt()}',
                          variant: HhChipVariant.gold,
                          height: 26,
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: AppColors.accent,
                        inactiveTrackColor: AppColors.divider,
                        thumbColor: AppColors.accent,
                        overlayColor: AppColors.accent.withOpacity(0.15),
                        rangeThumbShape: const RoundRangeSliderThumbShape(
                          enabledThumbRadius: 10,
                        ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('₹0', style: AppTextStyles.bodySm),
                        Text('₹5,000', style: AppTextStyles.bodySm),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    _section('Brand'),
                    for (final b in [
                      'Classmate',
                      'Camlin',
                      'Reynolds',
                      'Faber-Castell',
                    ])
                      _CheckRow(
                        label: b,
                        checked: _brands.contains(b),
                        onTap: () => setState(
                          () => _brands.contains(b)
                              ? _brands.remove(b)
                              : _brands.add(b),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'See more →',
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.accent,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    _section('Rating'),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final r in ['4★ & above', '3★ & above', 'All'])
                          HhChip(
                            label: r,
                            variant: _rating == r
                                ? HhChipVariant.active
                                : HhChipVariant.outline,
                            onTap: () => setState(() => _rating = r),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    key: const Key('filter_show_results_btn'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Show 24 Results',
                      style: AppTextStyles.labelLg.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  TextStyle get _h =>
      AppTextStyles.titleMd.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  Padding _section(String title) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(title, style: _h),
  );
}

class _CheckRow extends StatelessWidget {
  final String label;
  final bool checked;
  final VoidCallback onTap;
  const _CheckRow({
    required this.label,
    required this.checked,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: checked ? AppColors.primary : AppColors.surface,
                border: Border.all(
                  color: checked ? AppColors.primary : AppColors.stroke,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: AppColors.textOnPrimary,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTextStyles.bodyMd.copyWith(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
