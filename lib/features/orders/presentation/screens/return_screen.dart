import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';

class _RetItem {
  final String name;
  final String brand;
  final int qty;
  final num price;
  final String img;
  final HhPlaceholderVariant v;
  final bool selected;
  const _RetItem(
      this.name, this.brand, this.qty, this.price, this.img, this.v,
      {this.selected = false});
}

class ReturnScreen extends StatelessWidget {
  const ReturnScreen({super.key});

  static const _items = [
    _RetItem('Spiral Notebook A5', 'Classmate', 2, 170, 'NB A5',
        HhPlaceholderVariant.cream,
        selected: true),
    _RetItem('Ball Pen Pack — Blue', 'Reynolds', 1, 140, 'PEN',
        HhPlaceholderVariant.navy),
    _RetItem('Geometry Box 9-pc', 'Camlin', 1, 220, 'GEOMETRY',
        HhPlaceholderVariant.cream),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Request Return', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
              label: 'Submit Return Request',
              onTap: () => Navigator.of(context).pop()),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.accentSurface,
              border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 18, color: AppColors.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                            text: 'You can request a return within '),
                        TextSpan(
                          text: '7 days',
                          style: AppTextStyles.labelMd.copyWith(
                              fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        const TextSpan(
                            text:
                                ' of delivery. The item must be unused and in original packaging.'),
                      ],
                      style: AppTextStyles.bodyMd
                          .copyWith(fontSize: 12, height: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Select Items to Return',
              style: AppTextStyles.titleMd.copyWith(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm + 2),
          for (final it in _items) ...[
            HhCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: it.selected
                          ? AppColors.primary
                          : AppColors.surface,
                      border: Border.all(
                        color: it.selected ? AppColors.primary : AppColors.stroke,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: it.selected
                        ? const Icon(Icons.check_rounded,
                            size: 12, color: AppColors.textOnPrimary)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  HhProductPlaceholder(
                    label: it.img,
                    variant: it.v,
                    width: 48,
                    height: 48,
                    labelFontSize: 7,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(it.name,
                            style:
                                AppTextStyles.labelMd.copyWith(fontSize: 12)),
                        Text('Qty: ${it.qty} · ₹${it.price}',
                            style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          Text('Reason for Return',
              style: AppTextStyles.titleMd.copyWith(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md + 2, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.divider, width: 1.5),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Text('Damaged on arrival',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13)),
                const Spacer(),
                const Icon(Icons.expand_more_rounded,
                    size: 16, color: AppColors.textTertiary),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Additional Notes',
            hint: 'Tell us what happened...',
            controller: TextEditingController(
              text:
                  'The notebook cover was bent and the spiral was damaged when I opened the package.',
            ),
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Upload Photos (Optional)',
              style: AppTextStyles.labelMd
                  .copyWith(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: i < 2 ? AppColors.primary : AppColors.surface,
                    border: Border.all(
                      color: AppColors.stroke,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    i < 2 ? Icons.image_outlined : Icons.add_rounded,
                    size: 20,
                    color:
                        i < 2 ? AppColors.accent : AppColors.textTertiary,
                  ),
                ),
                if (i < 3) const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
