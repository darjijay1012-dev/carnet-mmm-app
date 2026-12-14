import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_app_bar.dart';
import '../../../../core/widgets/reveal.dart';
import '../../data/coupon_repository.dart';
import '../providers/cart_provider.dart';
import '../widgets/coupon_ticket.dart';

class CouponScreen extends ConsumerStatefulWidget {
  const CouponScreen({super.key});

  @override
  ConsumerState<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends ConsumerState<CouponScreen> {
  final TextEditingController _ctrl = TextEditingController();
  bool _applying = false;
  bool _focused = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _apply(String code) async {
    final c = code.trim();
    if (c.isEmpty) return;
    setState(() => _applying = true);
    final res = await ref.read(cartProvider.notifier).applyCoupon(c);
    if (!mounted) return;
    setState(() => _applying = false);
    res.fold(
      (f) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Coupon ${c.toUpperCase()} applied')),
        );
        context.pop();
      },
    );
  }

  void _explain(AvailableCoupon c) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            c.reason ?? 'This coupon can\'t be applied to your cart.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final available = ref.watch(availableCouponsProvider);
    final appliedCode = ref
        .watch(cartProvider)
        .maybeWhen(
          data: (d) => d.summary.appliedCouponCode,
          orElse: () => null,
        );
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const HhAppBar(title: 'Apply coupon'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.lg,
            ),
            child: _codeField(),
          ),
          Expanded(
            child: AsyncStateView<List<AvailableCoupon>>(
              value: available,
              onRetry: () => ref.invalidate(availableCouponsProvider),
              isEmpty: (l) => l.isEmpty,
              emptyIcon: Icons.local_offer_outlined,
              emptyTitle: 'No coupons available',
              emptyMessage:
                  'Check back later for new offers, or enter a code above.',
              loading: (_) => ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.xxl,
                  AppSpacing.gutter,
                  0,
                ),
                itemCount: 3,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, _) => HhShimmerBox(
                  height: 136,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
              ),
              data: (coupons) {
                final ready = coupons
                    .where((c) => c.status == CouponStatus.available)
                    .toList();
                final locked = coupons
                    .where((c) => c.status == CouponStatus.locked)
                    .toList();
                final used = coupons.where((c) => c.isUsed).toList();
                var index = 0;
                Widget card(AvailableCoupon c) {
                  final i = index++;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Reveal(
                      index: math.min(i, 8),
                      child: _CouponCard(
                        key: Key('coupon_item_${i}_card'),
                        c: c,
                        index: i,
                        applied: c.code == appliedCode,
                        onApply: () => _apply(c.code),
                        onExplain: () => _explain(c),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: () => ref.refresh(availableCouponsProvider.future),
                  child: RevealScope(
                    child: ListView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        0,
                        AppSpacing.gutter,
                        bottom,
                      ),
                      children: [
                        if (ready.isNotEmpty) ...[
                          const _SectionLabel('Available for you'),
                          for (final c in ready) card(c),
                        ],
                        if (locked.isNotEmpty) ...[
                          const _SectionLabel('Add more to unlock'),
                          for (final c in locked) card(c),
                        ],
                        if (used.isNotEmpty) ...[
                          const _SectionLabel('Already used'),
                          for (final c in used) card(c),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// "Promo code … Apply": the field and its action share one white bar.
  Widget _codeField() {
    return Focus(
      // Only listens: the field inside takes the focus.
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) => setState(() => _focused = f),
      child: AnimatedContainer(
        duration: AppMotion.base,
        curve: AppMotion.emphasized,
        height: 56,
        padding: const EdgeInsets.only(left: AppSpacing.lg, right: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: _focused ? AppColors.primary : AppColors.divider,
            width: _focused ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.confirmation_number_outlined,
              size: 20,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                key: const Key('coupon_code_field'),
                controller: _ctrl,
                style: AppTextStyles.labelLg.copyWith(
                  fontSize: 15,
                  letterSpacing: 1,
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  filled: false,
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'Enter coupon code',
                  hintStyle: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
                onSubmitted: _apply,
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _ctrl,
              builder: (_, value, _) {
                final hasCode = value.text.trim().isNotEmpty;
                return TextButton(
                  key: const Key('coupon_apply_btn'),
                  onPressed: _applying ? null : () => _apply(_ctrl.text),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(72, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md - 2),
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: AppMotion.base,
                    child: _applying
                        ? const SizedBox(
                            key: ValueKey('busy'),
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              strokeCap: StrokeCap.round,
                            ),
                          )
                        : Text(
                            'Apply',
                            key: const ValueKey('idle'),
                            style: AppTextStyles.labelLg.copyWith(
                              fontWeight: FontWeight.w700,
                              color: hasCode
                                  ? AppColors.primary
                                  : AppColors.textTertiary,
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, AppSpacing.md, 4, AppSpacing.md),
      child: Text(text.toUpperCase(), style: AppTextStyles.eyebrow),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final AvailableCoupon c;
  final int index;
  final bool applied;
  final VoidCallback onApply;
  final VoidCallback onExplain;
  const _CouponCard({
    super.key,
    required this.c,
    required this.index,
    required this.applied,
    required this.onApply,
    required this.onExplain,
  });

  String _capLabel() {
    final parts = <String>[];
    if (c.minOrderValue != null && c.minOrderValue! > 0) {
      parts.add('Min. order ${CurrencyFormatter.format(c.minOrderValue!)}');
    }
    if (c.maxDiscount != null) {
      parts.add('Max. discount ${CurrencyFormatter.format(c.maxDiscount!)}');
    }
    return parts.join(' · ');
  }

  String _footerNote() {
    if (c.isUsed && c.usedAt != null) {
      return 'Used on ${DateFormat('d MMM yyyy').format(c.usedAt!)}';
    }
    if (c.expiresAt != null) {
      return 'Expires ${DateFormat('d MMM yyyy').format(c.expiresAt!)}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final used = c.isUsed;
    final locked = c.status == CouponStatus.locked;
    final muted = used || locked;
    final cap = _capLabel();
    final description = c.description?.trim();
    final showDescription =
        description != null && description.isNotEmpty && description != c.title;

    return CouponTicket(
      color: applied
          ? AppColors.successSurface
          : used
          ? AppColors.surface3
          : AppColors.surface,
      borderColor: applied
          ? AppColors.success.withValues(alpha: 0.45)
          : AppColors.divider,
      elevated: !used,
      onTap: locked ? onExplain : null,
      footer: Row(
        children: [
          Expanded(
            child: Text(
              _footerNote(),
              style: AppTextStyles.bodySm,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (applied)
            const _Status(
              label: 'Applied',
              icon: Icons.check_circle_rounded,
              color: AppColors.success,
            )
          else if (used)
            const _Status(label: 'Used', color: AppColors.textTertiary)
          else if (locked)
            const _Status(
              label: 'Locked',
              icon: Icons.lock_outline_rounded,
              color: AppColors.textSecondary,
            )
          else
            TextButton(
              key: Key('coupon_item_${index}_apply_btn'),
              onPressed: onApply,
              style: TextButton.styleFrom(
                minimumSize: const Size(64, 40),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              ),
              child: Text(
                'Apply',
                style: AppTextStyles.labelLg.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CouponCodePill(
            code: c.code,
            muted: muted,
            strikethrough: used,
            background: applied ? AppColors.surface : null,
            foreground: applied ? AppColors.success : null,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            c.title,
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 15,
              color: used ? AppColors.textTertiary : AppColors.textPrimary,
            ),
          ),
          if (showDescription) ...[
            const SizedBox(height: 2),
            Text(
              description,
              style: AppTextStyles.bodyMd.copyWith(
                fontSize: 13,
                color: used ? AppColors.textTertiary : null,
              ),
            ),
          ],
          if (cap.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(cap, style: AppTextStyles.bodySm),
          ],
          if (locked && c.reason != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: AppColors.accentDark,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    c.reason!,
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.accentDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The state shown in a ticket's footer where the "Apply" action would be.
class _Status extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  const _Status({required this.label, this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppTextStyles.labelLg.copyWith(
              fontSize: 13.5,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
