import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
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
        color: plain ? AppColors.surfaceVariant : categoryTint(tint, index),
        borderRadius: radius,
      ),
      child: child,
    );
  }
}

/// − [qty] + with the number editable, styled like [HhStepper]. Clamped to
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
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md - 1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _QtyButton(
              key: const Key('bulk_qty_minus'),
              icon: Icons.remove_rounded,
              size: h,
              onTap: v > BulkLimits.minQty ? () => widget.onChanged(v - 1) : null,
            ),
            SizedBox(
              width: 64,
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
                style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                onChanged: _typed,
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            _QtyButton(
              key: const Key('bulk_qty_plus'),
              icon: Icons.add_rounded,
              size: h,
              isGold: true,
              onTap: v < BulkLimits.maxQty ? () => widget.onChanged(v + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool isGold;

  const _QtyButton({
    super.key,
    required this.icon,
    required this.size,
    this.onTap,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: isGold
          ? (enabled ? AppColors.accent : AppColors.accent.withOpacity(0.5))
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.55,
            color: isGold
                ? AppColors.textPrimary
                : (enabled ? AppColors.primary : AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}

/// Rounded status pill, the same shape as the ticket status chip.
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
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMd.copyWith(
          fontSize: 10.5,
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Small grey section heading used inside cards ("Items", "Quote", …).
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
            style: AppTextStyles.titleMd.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
