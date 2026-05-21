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

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});
  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  String _active = 'All';
  static const _tabs = [
    'All',
    'Spiral',
    'Single Line',
    'Square',
    'Drawing',
    'A4',
    'A5',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        titleSpacing: 0,
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'School Stationery '),
              TextSpan(
                text: '› Notebooks',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 14,
                ),
              ),
            ],
            style: AppTextStyles.labelLg.copyWith(fontSize: 14),
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          HhIconButton(
            icon: Icons.tune_rounded,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const FilterSheet(),
            ),
          ),
          HhIconButton(icon: Icons.grid_view_outlined, onTap: () {}),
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
                        text: '78',
                        style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                      ),
                      TextSpan(
                        text: ' Notebooks',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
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
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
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
              itemCount: DemoProducts.all.length,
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
    );
  }
}
