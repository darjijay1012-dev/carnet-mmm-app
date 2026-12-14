import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_sticky_bar.dart';
import '../../../../core/widgets/reveal.dart';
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
    4 => 'Very good',
    3 => 'Good',
    2 => 'Fair',
    1 => 'Poor',
    _ => 'Tap a star to rate',
  };

  Future<void> _submit() async {
    if (widget.productId.isEmpty) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a rating')));
      return;
    }
    if (_review.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review must be at least 10 characters')),
      );
      return;
    }
    setState(() => _submitting = true);
    final res = await ref
        .read(reviewsRepositoryProvider)
        .submit(
          widget.productId,
          rating: _rating,
          title: _title.text.trim().isEmpty ? null : _title.text.trim(),
          body: _review.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    res.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ref.invalidate(productReviewsProvider(widget.productId));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Review submitted')));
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
      extendBody: true,
      appBar: const HhAppBar(title: 'Write a review'),
      bottomNavigationBar: HhStickyBar(
        child: AppButton(
          key: const Key('write_review_submit_btn'),
          label: 'Submit review',
          isLoading: _submitting,
          onTap: _submitting ? null : _submit,
        ),
      ),
      body: RevealScope(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            MediaQuery.paddingOf(context).bottom + 96,
          ),
          children: [
            if (productAsync != null)
              Reveal(
                child: productAsync.maybeWhen(
                  data: (detail) {
                    final p = detail.card;
                    return HhCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          HhProductPlaceholder(
                            label: p.imageLabel,
                            variant: p.imageVariant,
                            imageUrl: p.imageUrl,
                            assetPath: p.assetPath,
                            width: 56,
                            height: 56,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.brand.toUpperCase(),
                                  style: AppTextStyles.eyebrow,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p.name,
                                  style: AppTextStyles.labelLg,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  orElse: () => const _ProductSkeleton(),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Reveal(
              index: 1,
              child: HhCard(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    Text('Your rating', style: AppTextStyles.titleLg),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          _StarButton(
                            key: Key('write_review_star_${i}_btn'),
                            value: i,
                            filled: i <= _rating,
                            onTap: () => setState(() => _rating = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AnimatedSwitcher(
                      duration: AppMotion.base,
                      switchInCurve: AppMotion.emphasized,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(a),
                          child: child,
                        ),
                      ),
                      child: Text(
                        _ratingLabel,
                        key: ValueKey(_rating),
                        style: _rating == 0
                            ? AppTextStyles.bodySm.copyWith(fontSize: 12.5)
                            : AppTextStyles.labelLg.copyWith(
                                color: AppColors.accentDark,
                                fontWeight: FontWeight.w700,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Reveal(
              index: 2,
              child: AppTextField(
                key: const Key('write_review_title_field'),
                label: 'Title (optional)',
                hint: 'Sum it up in a few words',
                controller: _title,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Reveal(
              index: 3,
              child: AppTextField(
                key: const Key('write_review_body_field'),
                label: 'Tell us what you think',
                hint: 'What did you like? (min 10 characters)',
                controller: _review,
                maxLines: 5,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_review.text.length} / 500',
                style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One star of the rating picker. A star that becomes filled pops up to size
/// with a little overshoot; an emptied one settles back down.
class _StarButton extends StatelessWidget {
  final int value;
  final bool filled;
  final VoidCallback onTap;
  const _StarButton({
    super.key,
    required this.value,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: filled,
      label: '$value ${value == 1 ? 'star' : 'stars'}',
      child: PressableScale(
        onTap: onTap,
        haptic: true,
        pressedScale: 0.8,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: AnimatedScale(
            scale: filled ? 1 : 0.84,
            duration: AppMotion.base,
            curve: filled ? AppMotion.spring : AppMotion.emphasized,
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              child: Icon(
                Icons.star_rounded,
                key: ValueKey(filled),
                size: 44,
                color: filled ? AppColors.accent : AppColors.stroke,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton();

  @override
  Widget build(BuildContext context) {
    return HhCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          HhShimmerBox(
            width: 56,
            height: 56,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          const SizedBox(width: AppSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HhShimmerBox(width: 64, height: 10),
                SizedBox(height: AppSpacing.sm),
                HhShimmerBox(width: 160, height: 13),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
