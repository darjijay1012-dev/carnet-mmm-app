import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// What a [MorphButton] is showing.
enum MorphState {
  /// The full-width call to action.
  idle,

  /// Working: the button draws itself in to a circle with a spinner, and soft
  /// rings pulse out from it, so the wait reads as progress, not a freeze.
  busy,

  /// Done: the button opens back out in green with a tick and [doneLabel].
  done,
}

/// The primary CTA that tells the story of its own action — "Add to bag"
/// becomes a spinner becomes "Added", "Pay ₹1,240" becomes a pulsing circle
/// becomes "Payment complete". The shape change is the feedback; nothing pops
/// up over it.
class MorphButton extends StatefulWidget {
  final String label;
  final String doneLabel;
  final Widget? leadingIcon;
  final MorphState state;
  final VoidCallback? onTap;
  final double height;

  const MorphButton({
    super.key,
    required this.label,
    this.doneLabel = 'Done',
    this.leadingIcon,
    this.state = MorphState.idle,
    this.onTap,
    this.height = 54,
  });

  @override
  State<MorphButton> createState() => _MorphButtonState();
}

class _MorphButtonState extends State<MorphButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rings = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _syncRings();
  }

  @override
  void didUpdateWidget(MorphButton old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _syncRings();
      if (widget.state == MorphState.done) HapticFeedback.mediumImpact();
    }
  }

  void _syncRings() {
    if (widget.state == MorphState.busy) {
      _rings.repeat();
    } else {
      _rings.stop();
    }
  }

  @override
  void dispose() {
    _rings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final enabled = widget.onTap != null && s == MorphState.idle;
    final h = widget.height;
    final gradient = switch (s) {
      MorphState.done => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF38AC5B), AppColors.success],
      ),
      _ when widget.onTap == null && s == MorphState.idle =>
        const LinearGradient(
          colors: [AppColors.surfaceVariant, AppColors.surfaceVariant],
        ),
      _ => AppColors.inkButton,
    };
    final fg = widget.onTap == null && s == MorphState.idle
        ? AppColors.textTertiary
        : AppColors.textOnPrimary;

    return LayoutBuilder(
      builder: (context, c) {
        final full = c.maxWidth.isFinite ? c.maxWidth : 320.0;
        final w = s == MorphState.busy ? h : full;
        return SizedBox(
          height: h,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (s == MorphState.busy)
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _rings,
                    builder: (_, _) => CustomPaint(
                      size: Size(h, h),
                      painter: _RingsPainter(_rings.value),
                    ),
                  ),
                ),
              GestureDetector(
                onTapDown: enabled
                    ? (_) => setState(() => _pressed = true)
                    : null,
                onTapUp: enabled
                    ? (_) => setState(() => _pressed = false)
                    : null,
                onTapCancel: enabled
                    ? () => setState(() => _pressed = false)
                    : null,
                onTap: enabled
                    ? () {
                        HapticFeedback.selectionClick();
                        widget.onTap!();
                      }
                    : null,
                child: AnimatedScale(
                  scale: _pressed ? 0.97 : 1,
                  duration: _pressed
                      ? const Duration(milliseconds: 110)
                      : AppMotion.base,
                  curve: _pressed ? Curves.easeOut : AppMotion.spring,
                  child: AnimatedContainer(
                    duration: AppMotion.slow,
                    curve: s == MorphState.busy
                        ? AppMotion.emphasized
                        : AppMotion.settle,
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(
                        s == MorphState.busy ? h / 2 : AppRadius.lg,
                      ),
                      boxShadow: widget.onTap == null && s == MorphState.idle
                          ? null
                          : AppShadows.cta,
                    ),
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        s == MorphState.busy ? h / 2 : AppRadius.lg,
                      ),
                      border: const Border(
                        top: BorderSide(color: Color(0x2EFFFFFF)),
                      ),
                    ),
                    child: ClipRect(
                      child: AnimatedSwitcher(
                        duration: AppMotion.base,
                        switchInCurve: AppMotion.emphasized,
                        switchOutCurve: AppMotion.exit,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: ScaleTransition(
                            scale: Tween(begin: 0.85, end: 1.0).animate(a),
                            child: child,
                          ),
                        ),
                        child: _content(s, fg),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _content(MorphState s, Color fg) {
    switch (s) {
      case MorphState.busy:
        return SizedBox(
          key: const ValueKey('busy'),
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            strokeCap: StrokeCap.round,
            valueColor: const AlwaysStoppedAnimation(AppColors.textOnPrimary),
            backgroundColor: Colors.white.withValues(alpha: 0.16),
          ),
        );
      case MorphState.done:
        return Row(
          key: const ValueKey('done'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                widget.doneLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      case MorphState.idle:
        return Padding(
          key: const ValueKey('idle'),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: fg, size: 17),
                  child: widget.leadingIcon!,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.button.copyWith(color: fg),
                ),
              ),
            ],
          ),
        );
    }
  }
}

/// Two soft rings expanding out of the busy circle, offset by half a cycle.
class _RingsPainter extends CustomPainter {
  final double t;
  const _RingsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.shortestSide / 2;
    for (final phase in const [0.0, 0.5]) {
      final p = (t + phase) % 1.0;
      final eased = Curves.easeOut.transform(p);
      final r = base + eased * base * 0.9;
      final alpha = (1 - p) * 0.28;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 + (1 - p) * 1.5
          ..color = AppColors.accent.withValues(alpha: alpha),
      );
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = AppColors.primary.withValues(
            alpha: alpha * 0.18 * math.max(0, 1 - p),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.t != t;
}
