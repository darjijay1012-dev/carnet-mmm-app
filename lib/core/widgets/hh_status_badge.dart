import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum OrderStatusKind {
  placed,
  confirmed,
  packed,
  dispatched,
  outForDelivery,
  delivered,
  cancelled,
  returnRequested,
}

/// Status pill: a tinted capsule with a leading dot in the status colour.
class HhStatusBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final double fontSize;

  const HhStatusBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.fontSize = 11,
  });

  factory HhStatusBadge.fromStatus(OrderStatusKind status) {
    final (bg, fg, label) = switch (status) {
      OrderStatusKind.placed => (
          AppColors.primarySurface,
          AppColors.primary,
          'Placed',
        ),
      OrderStatusKind.confirmed => (
          AppColors.warningSurface,
          AppColors.warningDark,
          'Confirmed',
        ),
      OrderStatusKind.packed => (
          AppColors.accentSurface,
          AppColors.accentDark,
          'Packed',
        ),
      OrderStatusKind.dispatched => (
          AppColors.primarySurface,
          AppColors.primary,
          'Dispatched',
        ),
      OrderStatusKind.outForDelivery => (
          AppColors.accentSurface,
          AppColors.accentDark,
          'Out for Delivery',
        ),
      OrderStatusKind.delivered => (
          AppColors.successSurface,
          AppColors.success,
          'Delivered',
        ),
      OrderStatusKind.cancelled => (
          AppColors.errorSurface,
          AppColors.error,
          'Cancelled',
        ),
      OrderStatusKind.returnRequested => (
          const Color(0xFFF2EDFA),
          const Color(0xFF6D3FB0),
          'Return Requested',
        ),
    };
    return HhStatusBadge(label: label, background: bg, foreground: fg);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, AppSpacing.md - 2, 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: foreground,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
