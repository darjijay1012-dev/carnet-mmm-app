import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';

class WriteReviewScreen extends StatefulWidget {
  const WriteReviewScreen({super.key});

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  int _rating = 4;
  final _review = TextEditingController(
    text:
        "Good paper quality, smooth writing. Spiral binding is sturdy and pages don't bleed.",
  );

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  String get _ratingLabel => switch (_rating) {
        5 => 'Excellent',
        4 => 'Very Good',
        3 => 'Good',
        2 => 'Fair',
        1 => 'Poor',
        _ => 'Tap to rate',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(10), child: HhBackButton()),
        title: Text('Write a Review', style: AppTextStyles.titleLg),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.surface,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            label: 'Submit Review',
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          HhCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const HhProductPlaceholder(
                  label: 'NB A5',
                  variant: HhPlaceholderVariant.cream,
                  width: 56,
                  height: 56,
                  labelFontSize: 8,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CLASSMATE',
                          style: AppTextStyles.bodySm.copyWith(
                            fontSize: 11,
                            letterSpacing: 0.4,
                          )),
                      const SizedBox(height: 2),
                      Text('Spiral Notebook A5 — 200 Pages',
                          style: AppTextStyles.labelMd.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
            child: Column(
              children: [
                Text(_rating == 0 ? 'Tap to rate' : 'Tap to rate',
                    style: AppTextStyles.labelMd.copyWith(
                        fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      GestureDetector(
                        onTap: () => setState(() => _rating = i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Icon(
                            Icons.star_rounded,
                            size: 36,
                            color: i <= _rating
                                ? AppColors.accent
                                : AppColors.divider,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(_ratingLabel,
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13)),
              ],
            ),
          ),
          AppTextField(
            label: 'Tell us what you think',
            hint: 'What did you like? (min 20 characters)',
            controller: _review,
            maxLines: 5,
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${_review.text.length} / 500',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Add Photos (Optional)',
              style: AppTextStyles.labelMd.copyWith(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(
                      color: AppColors.stroke,
                      width: 1.5,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    i == 0 ? Icons.image_outlined : Icons.add_rounded,
                    size: 20,
                    color: AppColors.textTertiary,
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
