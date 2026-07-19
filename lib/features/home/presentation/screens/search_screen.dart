import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_category_tile.dart';
import '../../../../core/widgets/hh_chip.dart';
import '../../../categories/presentation/providers/categories_providers.dart';
import '../../../categories/presentation/screens/categories_screen.dart'
    show categoryIcon, categoryTint, openCategory;
import '../../data/search_repository.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String term) {
    final q = term.trim();
    if (q.isEmpty) return;
    context.push('${AppRoutes.searchResults}?q=${Uri.encodeQueryComponent(q)}');
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(recentSearchesProvider).valueOrNull ?? const [];
    final trending = ref.watch(trendingSearchesProvider).valueOrNull ?? const [];
    final categories =
        ref.watch(categoriesListProvider).valueOrNull ?? const [];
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
                    bottom: BorderSide(color: AppColors.divider, width: 1)),
              ),
              child: Row(
                children: [
                  Semantics(
                    label: 'Back',
                    child: HhBackButton(key: const Key('search_backButton')),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      height: 44,
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border:
                            Border.all(color: AppColors.primary, width: 1.5),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              size: 18, color: AppColors.textTertiary),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: TextField(
                              key: const Key('search_input_field'),
                              controller: _controller,
                              autofocus: true,
                              autofillHints: const <String>[],
                              textInputAction: TextInputAction.search,
                              style:
                                  AppTextStyles.bodyLg.copyWith(fontSize: 15),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,
                                filled: false,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: 'Search notebooks, pens, paper...',
                              ),
                              onSubmitted: _runSearch,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _controller.clear(),
                            child: const Icon(Icons.close_rounded,
                                size: 16, color: AppColors.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                children: [
                  if (recent.isNotEmpty) ...[
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(0, AppSpacing.xl, 0, 10),
                      child: Row(
                        children: [
                          Text('Recent Searches',
                              style: AppTextStyles.labelMd.copyWith(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600)),
                          const Spacer(),
                          GestureDetector(
                            key: const Key('search_clear_all_btn'),
                            onTap: () =>
                                ref.read(recentSearchesProvider.notifier).clear(),
                            child: Text('Clear All',
                                style: AppTextStyles.labelMd.copyWith(
                                    color: AppColors.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (var ri = 0; ri < recent.length; ri++)
                          HhChip(
                            key: Key('search_recent_${ri}_chip'),
                            label: recent[ri],
                            variant: HhChipVariant.outline,
                            height: 30,
                            leadingIcon: Icons.history_rounded,
                            onTap: () => _runSearch(recent[ri]),
                          ),
                      ],
                    ),
                  ],
                  if (trending.isNotEmpty) ...[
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
                        for (var ti = 0; ti < trending.length; ti++)
                          HhChip(
                            key: Key('search_trending_${ti}_chip'),
                            label: trending[ti],
                            variant: HhChipVariant.outline,
                            height: 30,
                            leadingIcon: Icons.local_fire_department_rounded,
                            onTap: () => _runSearch(trending[ti]),
                          ),
                      ],
                    ),
                  ],
                  if (categories.isNotEmpty) ...[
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
                        for (var ci = 0;
                            ci < (categories.length > 8 ? 8 : categories.length);
                            ci++)
                          HhCategoryChip(
                            key: Key('search_category_${ci}_chip'),
                            label: categories[ci].name,
                            icon: categoryIcon(categories[ci].name),
                            tint: categoryTint(categories[ci].tint, ci),
                            size: 60,
                            onTap: () => openCategory(context, categories[ci]),
                          ),
                      ],
                    ),
                  ],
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
