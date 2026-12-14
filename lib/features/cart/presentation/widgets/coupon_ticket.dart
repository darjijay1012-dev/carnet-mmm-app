import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass.dart';

/// A coupon drawn as a paper ticket: a white card whose [footer] strip is
/// torn off along a dashed perforation, with a half-circle notch cut into
/// each side where the perforation meets the edge.
///
/// The notches are part of the card's shape (not painted over it), so the
/// canvas shows through them and the hairline edge and shadow follow the cut.
class CouponTicket extends StatelessWidget {
  /// The part above the perforation: code, title, conditions.
  final Widget child;

  /// The strip below the perforation, laid out in a fixed-height row —
  /// typically a short note on the left and the action on the right.
  final Widget footer;
  final Color color;
  final Color borderColor;
  final bool elevated;
  final VoidCallback? onTap;

  const CouponTicket({
    super.key,
    required this.child,
    required this.footer,
    this.color = AppColors.surface,
    this.borderColor = AppColors.divider,
    this.elevated = true,
    this.onTap,
  });

  static const double footerHeight = 52;
  static const double _notch = 9;

  @override
  Widget build(BuildContext context) {
    Widget ticket = DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: _TicketBorder(
          radius: AppRadius.xl,
          notch: _notch,
          footer: footerHeight,
          color: borderColor,
        ),
        shadows: elevated
            ? const [
                BoxShadow(
                  color: Color(0x0A1C2951),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md + 2,
            ),
            child: child,
          ),
          SizedBox(
            height: footerHeight,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: _notch + AppSpacing.xs,
                  right: _notch + AppSpacing.xs,
                  child: CustomPaint(
                    size: const Size.fromHeight(1),
                    painter: _DashPainter(color: borderColor),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.lg,
                      right: AppSpacing.sm,
                    ),
                    child: footer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap != null) {
      ticket = PressableScale(onTap: onTap, pressedScale: 0.985, child: ticket);
    }
    return ticket;
  }
}

/// The coupon code, set in monospace on a gold-tinted pill.
class CouponCodePill extends StatelessWidget {
  final String code;

  /// Greys the pill out (a coupon already used, or not yet unlocked).
  final bool muted;
  final bool strikethrough;
  final Color? background;
  final Color? foreground;

  const CouponCodePill({
    super.key,
    required this.code,
    this.muted = false,
    this.strikethrough = false,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final fg =
        foreground ?? (muted ? AppColors.textTertiary : AppColors.accentDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color:
            background ??
            (muted ? AppColors.surfaceVariant : AppColors.accentSurface),
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        code.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.mono.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: fg,
          decoration: strikethrough ? TextDecoration.lineThrough : null,
          decorationColor: fg,
        ),
      ),
    );
  }
}

class _TicketBorder extends ShapeBorder {
  final double radius;
  final double notch;
  final double footer;
  final Color color;

  const _TicketBorder({
    required this.radius,
    required this.notch,
    required this.footer,
    required this.color,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  Path _path(Rect rect) {
    final card = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final y = rect.bottom - footer;
    final cuts = Path()
      ..addOval(Rect.fromCircle(center: Offset(rect.left, y), radius: notch))
      ..addOval(Rect.fromCircle(center: Offset(rect.right, y), radius: notch));
    return Path.combine(PathOperation.difference, card, cuts);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      _path(rect.deflate(0.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
  }

  @override
  ShapeBorder scale(double t) => _TicketBorder(
    radius: radius * t,
    notch: notch * t,
    footer: footer * t,
    color: color,
  );

  @override
  bool operator ==(Object other) =>
      other is _TicketBorder &&
      other.radius == radius &&
      other.notch == notch &&
      other.footer == footer &&
      other.color == color;

  @override
  int get hashCode => Object.hash(radius, notch, footer, color);
}

/// The perforation between a ticket's body and its footer.
class _DashPainter extends CustomPainter {
  final Color color;
  const _DashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 5.0;
    const gap = 4.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      final end = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, 0.5), Offset(end, 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
