import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../data/reviews_repository.dart';
import '../providers/products_providers.dart';

class WriteReviewScreen extends ConsumerStatefulWidget {
  final String productId;
  const WriteReviewScreen({super.key, required this.productId});

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  int _rating = 0;
  final _title = TextEditingController();
  final _review = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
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

  Future<void> _submit() async {
    if (widget.productId.isEmpty) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }
    if (_review.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review must be at least 10 characters')),
      );
      return;
    }
    setState(() => _submitting = true);
    final res = await ref.read(reviewsRepositoryProvider).submit(
          widget.productId,
          rating: _rating,
          title: _title.text.trim().isEmpty ? null : _title.text.trim(),
          body: _review.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    res.fold(
      (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ref.invalidate(productReviewsProvider(widget.productId));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted')),
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = widget.productId.isEmpty
        ? null
        : ref.watch(productDetailProvider(widget.productId));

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
            key: const Key('write_review_submit_btn'),
            label: _submitting ? 'Submitting…' : 'Submit Review',
            onTap: _submitting ? null : _submit,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (productAsync != null)
            productAsync.maybeWhen(
              data: (detail) => HhCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    HhProductPlaceholder(
                      label: detail.card.brand.toUpperCase(),
                      imageUrl: detail.card.imageUrl,
                      width: 56,
                      height: 56,
                      labelFontSize: 8,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(detail.card.brand.toUpperCase(),
                              style: AppTextStyles.bodySm.copyWith(
                                fontSize: 11,
                                letterSpacing: 0.4,
                              )),
                          const SizedBox(height: 2),
                          Text(detail.card.name,
                              style: AppTextStyles.labelMd
                                  .copyWith(fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              orElse: () => const HhCard(
                padding: EdgeInsets.all(AppSpacing.md),
                child: SizedBox(height: 56),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
            child: Column(
              children: [
                Text('Your Rating',
                    style: AppTextStyles.labelMd.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      GestureDetector(
                        key: Key('write_review_star_${i}_btn'),
                        onTap: () => setState(() => _rating = i),
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 5),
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
            key: const Key('write_review_title_field'),
            label: 'Title (optional)',
            hint: 'Sum it up in a few words',
            controller: _title,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('write_review_body_field'),
            label: 'Tell us what you think',
            hint: 'What did you like? (min 10 characters)',
            controller: _review,
            maxLines: 5,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${_review.text.length} / 500',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
