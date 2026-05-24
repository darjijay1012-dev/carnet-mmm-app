import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/product.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../categories/presentation/screens/sub_category_screen.dart';

class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  const HhBackButton(),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.divider, width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 16,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'geometry box',
                            style: AppTextStyles.bodyMd.copyWith(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  HhIconButton(
                    key: const Key('search_results_filter_btn'),
                    icon: Icons.tune_rounded,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const FilterSheet(),
                    ),
                  ),
                ],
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
                          text: '24',
                          style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                        ),
                        TextSpan(
                          text: " results for 'geometry box'",
                          style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    key: const Key('search_results_sort_btn'),
                    children: [
                      Text(
                        'Sort: Relevance',
                        style: AppTextStyles.labelMd.copyWith(
                          fontSize: 13,
                          color: AppColors.primary,
                        ),
                      ),
                      const Icon(
                        Icons.expand_more_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  const HhChip(
                    key: Key('search_results_filter_0_chip'),
                    label: 'School Stationery',
                    variant: HhChipVariant.active,
                    trailing: Text('×', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const HhChip(
                    key: Key('search_results_filter_1_chip'),
                    label: '₹0–₹500',
                    variant: HhChipVariant.active,
                    trailing: Text('×', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const HhChip(
                    key: Key('search_results_more_filters_chip'),
                    label: 'More Filters',
                    variant: HhChipVariant.outline,
                    leadingIcon: Icons.tune_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: GridView.builder(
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
                itemCount: 6,
                itemBuilder: (_, i) {
                  final p = DemoProducts.all[i];
                  return ProductCard(
                    product: p,
                    onTap: () => context.push('${AppRoutes.product}/${p.id}'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
