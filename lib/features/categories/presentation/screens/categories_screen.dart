import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';

class _Cat {
  final String label;
  final int count;
  final IconData icon;
  final Color bg;
  final bool dark;
  const _Cat(this.label, this.count, this.icon, this.bg, {this.dark = false});
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const _cats = [
    _Cat('School Stationery', 247, Icons.book_outlined, AppColors.tintCream),
    _Cat('Office Supplies', 158, Icons.description_outlined, AppColors.tintSky),
    _Cat('Paper Products', 86, Icons.article_outlined, AppColors.surface3),
    _Cat('Art & Craft', 124, Icons.palette_outlined, AppColors.tintRose),
    _Cat('Computer Accessories', 64, Icons.memory_rounded,
        AppColors.tintLilac),
    _Cat('Books & Diaries', 92, Icons.menu_book_outlined,
        AppColors.tintPeach),
    _Cat('Gift & Packaging', 48, Icons.card_giftcard_rounded,
        AppColors.tintMint),
    _Cat('Bulk / Wholesale', 36, Icons.inventory_2_outlined,
        AppColors.primary,
        dark: true),
  ];

  @override
  Widget build(BuildContext context) {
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
            icon: Icons.search_rounded,
            onTap: () => context.push(AppRoutes.search),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Shop across ${_cats.length} categories',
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
            itemCount: _cats.length,
            itemBuilder: (_, i) => _CategoryCard(c: _cats[i]),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final _Cat c;
  const _CategoryCard({required this.c});

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.subCategory),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Container(
                height: 96,
                decoration: BoxDecoration(
                  color: c.bg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.lg),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  c.icon,
                  size: 42,
                  color: c.dark ? AppColors.accent : AppColors.primary,
                ),
              ),
              if (c.dark)
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Text(
                    'SAVE 10%',
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 9,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.label,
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
                  '${c.count} products',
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
