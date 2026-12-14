import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_product_placeholder.dart';
import '../../../../core/widgets/hh_status_badge.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Status
// ─────────────────────────────────────────────────────────────────────────────

/// Colours and glyph for an order status, in the same language as
/// [HhStatusBadge] so a status reads the same on every orders screen.
class OrderStatusLook {
  final Color background;
  final Color foreground;
  final IconData icon;
  const OrderStatusLook(this.background, this.foreground, this.icon);

  factory OrderStatusLook.of(String status) {
    OrderStatusLook from(OrderStatusKind kind, IconData icon) {
      final b = HhStatusBadge.fromStatus(kind);
      return OrderStatusLook(b.background, b.foreground, icon);
    }

    return switch (status) {
      'pending_payment' => const OrderStatusLook(
          AppColors.warningSurface,
          AppColors.accentDark,
          Icons.hourglass_top_rounded,
        ),
      'placed' => from(OrderStatusKind.placed, Icons.receipt_long_outlined),
      'confirmed' => from(OrderStatusKind.confirmed, Icons.task_alt_rounded),
      'packed' => from(OrderStatusKind.packed, Icons.inventory_2_outlined),
      'dispatched' || 'shipped' => from(
          OrderStatusKind.dispatched,
          Icons.local_shipping_outlined,
        ),
      'out_for_delivery' => from(
          OrderStatusKind.outForDelivery,
          Icons.delivery_dining_outlined,
        ),
      'delivered' => from(
          OrderStatusKind.delivered,
          Icons.check_circle_outline_rounded,
        ),
      'cancelled' => from(OrderStatusKind.cancelled, Icons.cancel_outlined),
      'returned' || 'refunded' => from(
          OrderStatusKind.returnRequested,
          Icons.assignment_return_outlined,
        ),
      _ when status.startsWith('return') => from(
          OrderStatusKind.returnRequested,
          Icons.assignment_return_outlined,
        ),
      _ => const OrderStatusLook(
          AppColors.surfaceVariant,
          AppColors.textSecondary,
          Icons.receipt_long_outlined,
        ),
    };
  }

  HhStatusBadge badge(String label, {double fontSize = 11}) => HhStatusBadge(
        label: label,
        background: background,
        foreground: foreground,
        fontSize: fontSize,
      );
}

/// The label the store sent, or a readable form of the raw status code.
String orderStatusText(String status, String label) {
  if (label.trim().isNotEmpty) return label;
  final s = status.replaceAll('_', ' ').trim();
  return s.isEmpty ? 'Processing' : s[0].toUpperCase() + s.substring(1);
}

/// How the customer pays, in words ("cod" → "Cash on delivery").
String paymentMethodText(String method) => switch (method.toLowerCase()) {
      'cod' => 'Cash on delivery',
      'online' || 'razorpay' => 'Online payment',
      '' => 'Payment',
      _ => method.toUpperCase(),
    };

/// The order's place on the Ordered → Shipped → Delivered line, or null when
/// its status is off that path (awaiting payment, cancelled, returned).
int? orderProgressStage(String status) => switch (status) {
      'placed' || 'confirmed' || 'packed' => 0,
      'dispatched' || 'shipped' || 'out_for_delivery' => 1,
      'delivered' => 2,
      _ => null,
    };

// ─────────────────────────────────────────────────────────────────────────────
// Shipment facts
// ─────────────────────────────────────────────────────────────────────────────

/// One line in an [OrderFactsTile].
class OrderFact {
  final String label;
  final String value;

  /// Shipment codes (AWB) are set in mono so they read out without ambiguity.
  final bool mono;
  const OrderFact(this.label, this.value, {this.mono = false});
}

/// Label / value lines on a recessed paper tile — courier and AWB under a
/// status headline.
class OrderFactsTile extends StatelessWidget {
  final List<OrderFact> facts;
  const OrderFactsTile({super.key, required this.facts});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md + 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          for (final f in facts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Text(
                    f.label,
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 13),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      f.value,
                      textAlign: TextAlign.right,
                      style: f.mono
                          ? AppTextStyles.mono.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            )
                          : AppTextStyles.labelLg.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Progress line
// ─────────────────────────────────────────────────────────────────────────────

/// Slim three-stop progress line: Ordered → Shipped → Delivered. Reached stops
/// are navy, the stop the order is at now is gold, the rest are hollow.
class OrderProgressLine extends StatelessWidget {
  /// 0 = ordered, 1 = shipped, 2 = delivered.
  final int stage;
  const OrderProgressLine({super.key, required this.stage});

  static const _labels = ['Ordered', 'Shipped', 'Delivered'];
  static const double _dot = 10;

  @override
  Widget build(BuildContext context) {
    final s = stage.clamp(0, 2);
    return Semantics(
      label: 'Order progress: ${_labels[s]}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _dot,
            child: LayoutBuilder(
              builder: (context, c) {
                final track = c.maxWidth - _dot;
                return Stack(
                  children: [
                    Positioned(
                      left: _dot / 2,
                      right: _dot / 2,
                      top: (_dot - 2) / 2,
                      height: 2,
                      child: const ColoredBox(color: AppColors.surfaceVariant),
                    ),
                    Positioned(
                      left: _dot / 2,
                      top: (_dot - 2) / 2,
                      height: 2,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: s / 2),
                        duration: AppMotion.slow,
                        curve: AppMotion.emphasized,
                        builder: (_, v, _) => SizedBox(
                          width: track * v,
                          child: const ColoredBox(color: AppColors.primary),
                        ),
                      ),
                    ),
                    for (var i = 0; i < 3; i++)
                      Positioned(
                        left: track * i / 2,
                        top: 0,
                        child: _Stop(
                          reached: i <= s,
                          current: i == s && s < 2,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Text(
                    _labels[i],
                    textAlign: switch (i) {
                      0 => TextAlign.left,
                      1 => TextAlign.center,
                      _ => TextAlign.right,
                    },
                    style: AppTextStyles.labelMd.copyWith(
                      fontSize: 11,
                      color: i <= s
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                      fontWeight: i == s ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  final bool reached;
  final bool current;
  const _Stop({required this.reached, required this.current});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.base,
      curve: AppMotion.emphasized,
      width: OrderProgressLine._dot,
      height: OrderProgressLine._dot,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: current
            ? AppColors.accent
            : reached
                ? AppColors.primary
                : AppColors.surface,
        border: reached
            ? null
            : Border.all(color: AppColors.stroke, width: 1.5),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Thumbnails
// ─────────────────────────────────────────────────────────────────────────────

/// Overlapping product thumbnails for an order: up to three tiles, each in a
/// white ring so neighbours separate cleanly; the last becomes "+N" when the
/// order holds more items than fit.
class OrderThumbStack extends StatelessWidget {
  final List<String?> images;

  /// Number of items in the order (may exceed [images]).
  final int count;
  final double size;

  const OrderThumbStack({
    super.key,
    required this.images,
    required this.count,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final total = math.max(count, images.length);
    var shown = images.take(3).toList();
    if (shown.isEmpty) shown = [null];
    var extra = total - shown.length;
    if (extra > 0 && shown.length == 3) {
      shown = shown.take(2).toList();
      extra += 1;
    }
    final tiles = <Widget>[
      for (final url in shown) _Thumb(url: url, size: size),
      if (extra > 0) _MoreTile(count: extra, size: size),
    ];
    final step = size - size * 0.3;
    return Semantics(
      label: total == 1 ? '1 item' : '$total items',
      excludeSemantics: true,
      child: SizedBox(
        width: size + step * (tiles.length - 1),
        height: size,
        child: Stack(
          children: [
            // Painted last-first so the leftmost tile sits on top.
            for (var i = tiles.length - 1; i >= 0; i--)
              Positioned(left: step * i, top: 0, child: tiles[i]),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final String? url;
  final double size;
  const _Thumb({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    final outer = size >= 44 ? AppRadius.md : AppRadius.sm;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(outer),
        border: Border.all(color: AppColors.surface, width: 2),
        boxShadow: AppShadows.soft,
      ),
      child: Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(outer - 2),
          border: Border.all(color: AppColors.divider.withValues(alpha: 0.8)),
        ),
        child: HhProductPlaceholder(
          label: 'Item',
          imageUrl: url,
          borderRadius: BorderRadius.circular(outer - 2),
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final int count;
  final double size;
  const _MoreTile({required this.count, required this.size});

  @override
  Widget build(BuildContext context) {
    final outer = size >= 44 ? AppRadius.md : AppRadius.sm;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(outer),
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      child: Text(
        '+$count',
        style: AppTextStyles.labelMd.copyWith(
          fontSize: size >= 44 ? 13 : 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Choices
// ─────────────────────────────────────────────────────────────────────────────

/// The navy selection mark: a radio ring, or a rounded check box when
/// [multi] (several can be picked).
class ChoiceMark extends StatelessWidget {
  final bool selected;
  final bool multi;
  const ChoiceMark({super.key, required this.selected, this.multi = false});

  @override
  Widget build(BuildContext context) {
    const size = 22.0;
    final radius = multi
        ? BorderRadius.circular(7)
        : BorderRadius.circular(AppRadius.full);
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: multi && selected ? AppColors.primary : AppColors.surface,
        borderRadius: radius,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.stroke,
          width: selected && !multi ? 1.8 : 1.5,
        ),
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: AppMotion.base,
        curve: AppMotion.spring,
        child: multi
            ? const Icon(
                Icons.check_rounded,
                size: 15,
                color: AppColors.textOnPrimary,
              )
            : Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
      ),
    );
  }
}

/// A white group of single-choice rows separated by inset hairlines — the
/// reason pickers in the cancel sheet and the return form.
class ChoiceGroup extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;
  final bool enabled;

  const ChoiceGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.only(left: AppSpacing.lg + 22 + 12),
                    child: Divider(height: 1),
                  ),
                _ChoiceRow(
                  label: options[i],
                  selected: options[i] == selected,
                  onTap: enabled ? () => onSelect(options[i]) : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressableScale(
        pressedScale: 0.985,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.base,
            curve: AppMotion.emphasized,
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            color: selected
                ? AppColors.primarySurface.withValues(alpha: 0.45)
                : Colors.transparent,
            child: Row(
              children: [
                ChoiceMark(selected: selected),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.labelLg.copyWith(
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
