import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// How a glass surface is tinted.
enum GlassTone {
  /// White frost — over photos, the canvas and scrolling content.
  light,

  /// Faint white frost for controls sitting on the navy header.
  onNavy,

  /// Paper-tinted frost for pinned headers on the beige canvas.
  canvas,

  /// Ink frost — the "Paid" island, toasts.
  ink,
}

/// A frosted-glass surface: what is behind it is blurred and shows through a
/// translucent fill. The edge is a lit rim — bright where light would catch
/// the top-left edge, fading out towards the bottom-right — and the top of
/// the pane carries a faint sheen, which is what makes it read as glass
/// rather than as a translucent rectangle.
///
/// Glass only reads as glass when something moves behind it, so it is used
/// for things that float over scrolling content — the tab dock, sticky
/// action bars, sheets, pinned headers and buttons laid over product photos —
/// not for ordinary cards.
class Glass extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final GlassTone tone;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadow;
  final Color? color;
  final bool border;

  /// The faint highlight across the top of the pane.
  final bool sheen;

  const Glass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.tone = GlassTone.light,
    this.blur = 24,
    this.padding,
    this.shadow,
    this.color,
    this.border = true,
    this.sheen = true,
  });

  Color get _fill =>
      color ??
      switch (tone) {
        GlassTone.light => AppColors.glassFill,
        GlassTone.onNavy => AppColors.glassOnNavy,
        GlassTone.canvas => AppColors.glassCanvas,
        GlassTone.ink => AppColors.glassInk,
      };

  (Color, Color) get _rim => switch (tone) {
        GlassTone.light => (const Color(0xF2FFFFFF), const Color(0x33FFFFFF)),
        GlassTone.onNavy => (const Color(0x4DFFFFFF), const Color(0x0DFFFFFF)),
        GlassTone.canvas => (const Color(0xCCFFFFFF), const Color(0x80E8E4DC)),
        GlassTone.ink => (const Color(0x40FFFFFF), const Color(0x0AFFFFFF)),
      };

  double get _sheenAlpha => switch (tone) {
        GlassTone.light => 0.45,
        GlassTone.onNavy => 0.07,
        GlassTone.canvas => 0.3,
        GlassTone.ink => 0.06,
      };

  @override
  Widget build(BuildContext context) {
    final rim = _rim;
    Widget pane = padding == null ? child : Padding(padding: padding!, child: child);
    if (sheen || border) {
      pane = CustomPaint(
        // The sheen lies on the pane, under whatever sits on the glass; the
        // rim is drawn last so nothing covers the lit edge.
        painter: sheen
            ? _GlassPainter(
                radius: borderRadius,
                rimFrom: null,
                rimTo: rim.$2,
                sheen: _sheenAlpha,
              )
            : null,
        foregroundPainter: border
            ? _GlassPainter(
                radius: borderRadius,
                rimFrom: rim.$1,
                rimTo: rim.$2,
                sheen: 0,
              )
            : null,
        child: pane,
      );
    }
    Widget surface = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(color: _fill, borderRadius: borderRadius),
          child: pane,
        ),
      ),
    );
    if (shadow != null && shadow!.isNotEmpty) {
      surface = DecoratedBox(
        decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: shadow),
        child: surface,
      );
    }
    return surface;
  }
}

class _GlassPainter extends CustomPainter {
  final BorderRadius radius;
  final Color? rimFrom;
  final Color rimTo;
  final double sheen;

  const _GlassPainter({
    required this.radius,
    required this.rimFrom,
    required this.rimTo,
    required this.sheen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);
    if (sheen > 0) {
      final h = size.height.clamp(0.0, 64.0);
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: sheen),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, h));
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, h), paint);
      canvas.restore();
    }
    if (rimFrom != null) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [rimFrom!, rimTo],
        ).createShader(rect);
      canvas.drawRRect(rrect.deflate(0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.radius != radius ||
      old.rimFrom != rimFrom ||
      old.rimTo != rimTo ||
      old.sheen != sheen;
}

/// Round frosted button, used over product photos and on the navy header.
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final GlassTone tone;
  final Color? iconColor;
  final int badge;
  final String? semanticLabel;

  const GlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 42,
    this.iconSize = 20,
    this.tone = GlassTone.light,
    this.iconColor,
    this.badge = 0,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final fg = iconColor ??
        (tone == GlassTone.onNavy || tone == GlassTone.ink
            ? AppColors.textOnPrimary
            : AppColors.textPrimary);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.9,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Glass(
                  tone: tone,
                  blur: 18,
                  borderRadius: BorderRadius.circular(size / 2),
                  shadow: tone == GlassTone.light ? AppShadows.float : null,
                  child: Center(child: Icon(icon, size: iconSize, color: fg)),
                ),
              ),
              if (badge > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: CountBadge(count: badge),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small brass count pill used on bag icons. When the count changes the new
/// number drops in from above and lands with a small bounce.
class CountBadge extends StatelessWidget {
  final int count;
  final Color color;
  final Color textColor;
  const CountBadge({
    super.key,
    required this.count,
    this.color = AppColors.accent,
    this.textColor = AppColors.textOnAccent,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.slow,
      switchInCurve: AppMotion.spring,
      switchOutCurve: AppMotion.exit,
      transitionBuilder: (child, a) => ScaleTransition(
        scale: Tween<double>(begin: 0.4, end: 1).animate(a),
        child: FadeTransition(opacity: a, child: child),
      ),
      child: Container(
        key: ValueKey(count),
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(color: AppColors.surface, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(
          count > 99 ? '99+' : '$count',
          style: AppTextStyles.labelMd.copyWith(
            color: textColor,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// Scales its child down slightly while pressed and springs back on release —
/// the tactile response every tappable surface in the app shares. Uses a
/// [Listener], so it composes with an [InkWell] inside it; pass [onTap] to
/// make it the tap target itself.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.haptic = false,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;
  Offset? _origin;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    Widget child = AnimatedScale(
      scale: _down ? widget.pressedScale : 1,
      duration: _down ? const Duration(milliseconds: 110) : AppMotion.base,
      curve: _down ? Curves.easeOut : AppMotion.spring,
      child: widget.child,
    );
    if (widget.onTap != null) {
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (widget.haptic) HapticFeedback.selectionClick();
          widget.onTap!();
        },
        child: child,
      );
    }
    return Listener(
      onPointerDown: (e) {
        _origin = e.position;
        _set(true);
      },
      // A finger that starts on a card and drags is scrolling, not pressing.
      onPointerMove: (e) {
        if (_down && _origin != null && (e.position - _origin!).distance > 8) {
          _set(false);
        }
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: child,
    );
  }
}

/// The grabber at the top of every bottom sheet.
class SheetHandle extends StatelessWidget {
  final Color? color;
  const SheetHandle({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          color: color ?? AppColors.stroke,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    );
  }
}

/// A modal sheet surface: frosted white glass with the rounded top every
/// sheet in the app shares. Use as the root of a `showModalBottomSheet`
/// builder with `backgroundColor: Colors.transparent`.
class GlassSheet extends StatelessWidget {
  final Widget child;
  final bool handle;
  final EdgeInsets padding;

  const GlassSheet({
    super.key,
    required this.child,
    this.handle = true,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Glass(
      blur: 30,
      color: AppColors.glassFillStrong,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (handle) const SheetHandle(),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}
