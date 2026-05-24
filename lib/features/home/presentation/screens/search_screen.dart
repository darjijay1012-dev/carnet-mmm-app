import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_category_tile.dart';
import '../../../../core/widgets/hh_chip.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  static const _recent = [
    'Classmate notebook',
    'Geometry box',
    'A4 paper',
    'Stapler'
  ];
  static const _trending = [
    'Classmate Notebook',
    'Geometry Box',
    'A4 Paper',
    'Stapler',
    'Sketch Pens',
    'Registers',
    'Ball Pen Set',
    'Copier Paper',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                    bottom:
                        BorderSide(color: AppColors.divider, width: 1)),
              ),
              child: Row(
                children: [
                  const HhBackButton(),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border:
                            Border.all(color: AppColors.primary, width: 1.5),
                        borderRadius:
                            BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              size: 18, color: AppColors.textTertiary),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: TextField(
                              key: const Key('search_input_field'),
                              autofocus: true,
                              style: AppTextStyles.bodyLg.copyWith(fontSize: 15),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Search notebooks, pens, paper...',
                              ),
                              onSubmitted: (_) =>
                                  context.push(AppRoutes.searchResults),
                            ),
                          ),
                          const Icon(Icons.close_rounded,
                              size: 16, color: AppColors.textTertiary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, AppSpacing.xl, 0, 10),
                    child: Row(
                      children: [
                        Text('Recent Searches',
                            style: AppTextStyles.labelMd.copyWith(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text('Clear All',
                            key: const Key('search_clear_all_btn'),
                            style: AppTextStyles.labelMd.copyWith(
                                color: AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var ri = 0; ri < _recent.length; ri++)
                        HhChip(
                          key: Key('search_recent_${ri}_chip'),
                          label: _recent[ri],
                          variant: HhChipVariant.outline,
                          height: 30,
                          leadingIcon: Icons.history_rounded,
                          trailing: const Text('×',
                              style: TextStyle(
                                  color: AppColors.textTertiary, fontSize: 14)),
                          onTap: () => context.push(AppRoutes.searchResults),
                        ),
                    ],
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(0, AppSpacing.xxl, 0, 10),
                    child: Text('Trending Now 🔥',
                        style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600)),
                  ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var ti = 0; ti < _trending.length; ti++)
                        HhChip(
                          key: Key('search_trending_${ti}_chip'),
                          label: _trending[ti],
                          variant: HhChipVariant.outline,
                          height: 30,
                          leadingIcon: Icons.local_fire_department_rounded,
                          onTap: () => context.push(AppRoutes.searchResults),
                        ),
                    ],
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(0, AppSpacing.xxl, 0, 10),
                    child: Text('Popular Categories',
                        style: AppTextStyles.labelMd.copyWith(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600)),
                  ),
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.78,
                    children: [
                      HhCategoryChip(
                        key: const Key('search_category_0_chip'),
                        label: 'School',
                        icon: Icons.book_outlined,
                        tint: AppColors.tintCream,
                        size: 60,
                      ),
                      HhCategoryChip(
                        key: const Key('search_category_1_chip'),
                        label: 'Office',
                        icon: Icons.description_outlined,
                        tint: AppColors.tintSky,
                        size: 60,
                      ),
                      HhCategoryChip(
                        key: const Key('search_category_2_chip'),
                        label: 'Art',
                        icon: Icons.palette_outlined,
                        tint: AppColors.tintRose,
                        size: 60,
                      ),
                      HhCategoryChip(
                        key: const Key('search_category_3_chip'),
                        label: 'Writing',
                        icon: Icons.edit_outlined,
                        tint: AppColors.tintMint,
                        size: 60,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
