import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass.dart';
import '../../../../core/widgets/hh_status_badge.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../categories/presentation/screens/categories_screen.dart'
    show categoryIcon, categoryTint;
import '../../domain/bulk_request_draft.dart';

/// The tile shown beside a bulk line: the product's or category's picture when
/// it has one, otherwise the same tinted glyph the Home and Categories screens
/// use for a category. Custom items (and products without a picture) get a
/// generic box.
class BulkItemIcon extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String? tint;
  final bool isCustom;
  final bool isProduct;
  final int index;
  final double size;

  const BulkItemIcon({
    super.key,
    required this.name,
    this.imageUrl,
    this.tint,
    this.isCustom = false,
    this.isProduct = false,
    this.index = 0,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    final url = imageUrl;
    final plain = isCustom || isProduct;
    final Widget child;
    if (!isCustom && url != null && url.startsWith('http')) {
      child = AppNetworkImage(
        url: url,
        width: size,
        height: size,
        borderRadius: radius,
      );
    } else {
      child = Icon(
        isCustom
            ? Icons.edit_note_rounded
            : isProduct
                ? Icons.inventory_2_outlined
                : categoryIcon(name),
        size: size * 0.5,
        color: AppColors.primary,
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: plain ? AppColors.background : categoryTint(tint, index),
        borderRadius: radius,
      ),
      child: child,
    );
  }
}

/// − [qty] + with the number editable, styled like `HhStepper`. Clamped to
/// [BulkLimits.minQty]..[BulkLimits.maxQty].
class BulkQtyControl extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final double height;

  const BulkQtyControl({
    super.key,
    required this.value,
    required this.onChanged,
    this.height = 34,
  });

  @override
  State<BulkQtyControl> createState() => _BulkQtyControlState();
}

class _BulkQtyControlState extends State<BulkQtyControl> {
  late final TextEditingController _ctrl =
      TextEditingController(text: '${widget.value}');
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      // Leaving the field empty or at 0 snaps back to the current value.
      if (!_focus.hasFocus) _sync(force: true);
    });
  }

  @override
  void didUpdateWidget(covariant BulkQtyControl old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _sync();
  }

  void _sync({bool force = false}) {
    final text = '${widget.value}';
    if (_ctrl.text == text) return;
    if (!force && _focus.hasFocus && int.tryParse(_ctrl.text) == widget.value) {
      return;
    }
    _ctrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _typed(String raw) {
    final n = int.tryParse(raw);
    if (n == null || n < BulkLimits.minQty) return; // wait for a real number
    final clamped = clampBulkQty(n);
    if (clamped != n) {
      final text = '$clamped';
      _ctrl.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    if (clamped != widget.value) widget.onChanged(clamped);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final v = widget.value;
    return Container(
      height: h,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            key: const Key('bulk_qty_minus'),
            icon: Icons.remove_rounded,
            size: h - 6,
            semantic: 'Decrease quantity',
            onTap: v > BulkLimits.minQty ? () => widget.onChanged(v - 1) : null,
          ),
          SizedBox(
            width: 60,
            child: TextField(
              key: const Key('bulk_qty_field'),
              controller: _ctrl,
              focusNode: _focus,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              style: AppTextStyles.labelLg.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              onChanged: _typed,
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          _QtyButton(
            key: const Key('bulk_qty_plus'),
            icon: Icons.add_rounded,
            size: h - 6,
            filled: true,
            semantic: 'Increase quantity',
            onTap: v < BulkLimits.maxQty ? () => widget.onChanged(v + 1) : null,
          ),
        ],
      ),
    );
  }
}

/// A round − / + button, matching [HhStepper]'s: the − on paper, the + in
/// solid navy.
class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool filled;
  final String semantic;

  const _QtyButton({
    super.key,
    required this.icon,
    required this.size,
    required this.semantic,
    this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semantic,
      child: PressableScale(
        pressedScale: 0.85,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled
                ? (enabled ? AppColors.primary : AppColors.surfaceVariant)
                : AppColors.background,
          ),
          child: Icon(
            icon,
            size: size * 0.56,
            color: filled
                ? (enabled ? AppColors.textOnPrimary : AppColors.textTertiary)
                : (enabled ? AppColors.textPrimary : AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}

/// Status pill for a bulk request or its payment — an [HhStatusBadge] with
/// colours chosen for the status.
class BulkPill extends StatelessWidget {
  final String label;
  final Color foreground;
  final Color background;

  const BulkPill({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
  });

  /// Colours for a request status.
  factory BulkPill.status(String status, String label) {
    final (fg, bg) = switch (status) {
      'received' => (AppColors.accentDark, AppColors.accentSurface),
      'in_review' => (AppColors.primary, AppColors.primarySurface),
      'quoted' => (AppColors.accentDark, AppColors.accentLight),
      'invoiced' => (AppColors.primary, AppColors.primarySurface),
      'paid' || 'completed' => (AppColors.success, AppColors.successSurface),
      'cancelled' => (AppColors.error, AppColors.errorSurface),
      _ => (AppColors.textSecondary, AppColors.surfaceVariant),
    };
    return BulkPill(label: label, foreground: fg, background: bg);
  }

  /// Colours for a payment status.
  factory BulkPill.payment(String status, String label) {
    final (fg, bg) = switch (status) {
      'paid' => (AppColors.success, AppColors.successSurface),
      'partial' => (AppColors.primary, AppColors.primarySurface),
      _ => (AppColors.accentDark, AppColors.accentSurface),
    };
    return BulkPill(label: label, foreground: fg, background: bg);
  }

  @override
  Widget build(BuildContext context) => HhStatusBadge(
        label: label,
        background: background,
        foreground: foreground,
      );
}

/// The heading at the top of a card ("Items", "Quote", …), with an optional
/// trailing widget such as a status pill or a count.
class BulkCardTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const BulkCardTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.titleMd.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
