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
}

/// A frosted-glass surface: the content behind it is blurred and shows
/// through a translucent fill, edged with a 1px light border.
///
/// Glass only reads as glass when something moves behind it, so it is used
/// for things that float over scrolling content — the nav dock, sticky
/// action bars, pinned headers and buttons laid over product photos — rather
/// than for ordinary cards.
class Glass extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final GlassTone tone;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? shadow;
  final Color? color;
  final bool border;

  const Glass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.tone = GlassTone.light,
    this.blur = 22,
    this.padding,
    this.shadow,
    this.color,
    this.border = true,
  });

  Color get _fill =>
      color ??
      switch (tone) {
        GlassTone.light => AppColors.glassFill,
        GlassTone.onNavy => AppColors.glassOnNavy,
        GlassTone.canvas => AppColors.glassCanvas,
      };

  Color get _border => switch (tone) {
        GlassTone.light => AppColors.glassBorder,
        GlassTone.onNavy => AppColors.glassOnNavyBorder,
        GlassTone.canvas => AppColors.divider.withValues(alpha: 0.7),
      };

  @override
  Widget build(BuildContext context) {
    Widget surface = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: borderRadius,
            border: border ? Border.all(color: _border, width: 1) : null,
          ),
          child: padding == null ? child : Padding(padding: padding!, child: child),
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
        (tone == GlassTone.onNavy ? AppColors.textOnPrimary : AppColors.textPrimary);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: PressableScale(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Glass(
                  tone: tone,
                  blur: 16,
                  borderRadius: BorderRadius.circular(size / 2),
                  shadow: tone == GlassTone.light ? AppShadows.float : null,
                  child: Center(child: Icon(icon, size: iconSize, color: fg)),
                ),
              ),
              if (badge > 0)
                Positioned(
                  top: -3,
                  right: -3,
                  child: CountBadge(count: badge),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small gold count pill used on cart icons.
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
      duration: AppMotion.base,
      switchInCurve: AppMotion.spring,
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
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
          ),
        ),
      ),
    );
  }
}

/// Scales its child down slightly while pressed — the tactile response every
/// tappable surface in the app shares. Uses a [Listener], so it composes with
/// an [InkWell] inside it; pass [onTap] to make it the tap target itself.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.95,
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
      duration: AppMotion.fast,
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
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4.5,
        margin: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.stroke,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    );
  }
}
