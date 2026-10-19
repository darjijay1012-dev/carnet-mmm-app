import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/hh_back_button.dart';
import '../../../../core/widgets/hh_card.dart';
import '../../data/coupon_repository.dart';
import '../providers/cart_provider.dart';

class CouponScreen extends ConsumerStatefulWidget {
  const CouponScreen({super.key});

  @override
  ConsumerState<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends ConsumerState<CouponScreen> {
  final TextEditingController _ctrl = TextEditingController();
  bool _applying = false;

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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(10),
          child: HhBackButton(),
        ),
        title: Text('Apply Coupon', style: AppTextStyles.titleLg),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md + 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.divider, width: 1.5),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      key: const Key('coupon_code_field'),
                      controller: _ctrl,
                      style: AppTextStyles.bodyLg.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        filled: false,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: 'Enter Coupon Code',
                      ),
                      onSubmitted: _apply,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 90,
                  child: AppButton(
                    key: const Key('coupon_apply_btn'),
                    label: _applying ? '...' : 'Apply',
                    size: AppButtonSize.medium,
                    onTap: _applying ? null : () => _apply(_ctrl.text),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncStateView<List<AvailableCoupon>>(
              value: available,
              onRetry: () => ref.invalidate(availableCouponsProvider),
              isEmpty: (l) => l.isEmpty,
              emptyIcon: Icons.local_offer_outlined,
              emptyTitle: 'No coupons available',
              emptyMessage:
                  'Check back later for new offers, or apply a code directly above.',
              loading: (_) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: 4,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, __) => const HhShimmerBox(height: 80),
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
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
                    child: _CouponCard(
                      key: Key('coupon_item_${i}_card'),
                      c: c,
                      index: i,
                      applied: c.code == appliedCode,
                      onApply: () => _apply(c.code),
                      onExplain: () => _explain(c),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => ref.refresh(availableCouponsProvider.future),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    children: [
                      if (ready.isNotEmpty) ...[
                        const _SectionLabel('AVAILABLE FOR YOU'),
                        for (final c in ready) card(c),
                      ],
                      if (locked.isNotEmpty) ...[
                        const _SectionLabel('ADD MORE TO UNLOCK'),
                        for (final c in locked) card(c),
                      ],
                      if (used.isNotEmpty) ...[
                        const _SectionLabel('ALREADY USED'),
                        for (final c in used) card(c),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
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
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTextStyles.labelMd.copyWith(
          fontSize: 12,
          color: AppColors.textTertiary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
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

  String _expiresLabel() {
    if (c.expiresAt == null) return '';
    return 'Expires ${DateFormat('d MMM yyyy').format(c.expiresAt!)}';
  }

  String _capLabel() {
    final parts = <String>[];
    if (c.maxDiscount != null) parts.add('Max ₹${c.maxDiscount}');
    if (c.minOrderValue != null && c.minOrderValue! > 0) {
      parts.add('Min ₹${c.minOrderValue}');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final used = c.isUsed;
    final locked = c.status == CouponStatus.locked;
    final muted = used || locked;

    final card = HhCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      color: used ? AppColors.surfaceVariant : null,
      border: applied
          ? Border.all(color: AppColors.success, width: 1.5)
          : used
          ? Border.all(color: AppColors.divider)
          : null,
      shadow: used ? const [] : null,
      onTap: locked ? onExplain : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: used ? AppColors.divider : AppColors.accentSurface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              used
                  ? Icons.check_circle_outline_rounded
                  : Icons.local_offer_outlined,
              size: 20,
              color: used ? AppColors.textTertiary : AppColors.accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.code,
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: muted ? AppColors.textTertiary : null,
                    decoration: used ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.title,
                  style: AppTextStyles.labelMd.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: used ? AppColors.textTertiary : null,
                  ),
                ),
                if (_capLabel().isNotEmpty)
                  Text(
                    _capLabel(),
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                  ),
                if (used && c.usedAt != null)
                  Text(
                    'Used on ${DateFormat('d MMM yyyy').format(c.usedAt!)}',
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                  )
                else if (_expiresLabel().isNotEmpty)
                  Text(
                    _expiresLabel(),
                    style: AppTextStyles.bodySm.copyWith(fontSize: 11),
                  ),
                if (locked && c.reason != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 12,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          c.reason!,
                          style: AppTextStyles.labelMd.copyWith(
                            fontSize: 11,
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (applied)
            const _Pill(
              label: 'Applied',
              icon: Icons.check_rounded,
              fg: AppColors.success,
              bg: AppColors.successSurface,
            )
          else if (used)
            const _Pill(
              label: 'USED',
              fg: AppColors.textTertiary,
              bg: AppColors.divider,
            )
          else if (locked)
            const _Pill(
              label: 'Locked',
              icon: Icons.lock_outline_rounded,
              fg: AppColors.textSecondary,
              bg: AppColors.surfaceVariant,
            )
          else
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: InkWell(
                key: Key('coupon_item_${index}_apply_btn'),
                onTap: onApply,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md - 2,
                    vertical: 6,
                  ),
                  child: Text(
                    'Apply',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.textOnPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return used ? Opacity(opacity: 0.75, child: card) : card;
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color fg;
  final Color bg;
  const _Pill({
    required this.label,
    this.icon,
    required this.fg,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 11,
              color: fg,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
