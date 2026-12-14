import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class TimelineStep {
  final String label;
  final String date;
  final bool done;
  final bool active;
  final bool upcoming;
  const TimelineStep({
    required this.label,
    required this.date,
    this.done = false,
    this.active = false,
    this.upcoming = false,
  });
}

/// Vertical order timeline: navy check dots for completed steps, a gold
/// pulsing ring on the step in progress, hollow dots for what is still to
/// come, joined by hairline connectors that fill navy as steps complete.
class HhTimeline extends StatelessWidget {
  final List<TimelineStep> steps;
  const HhTimeline({super.key, required this.steps});

  static const double _dot = 22;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _dot,
                  child: Column(
                    children: [
                      _Dot(step: steps[i]),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: _Connector(filled: steps[i].done),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md + 2),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 1,
                      bottom: i < steps.length - 1 ? AppSpacing.xl : 0,
                    ),
                    child: _StepText(step: steps[i]),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepText extends StatelessWidget {
  final TimelineStep step;
  const _StepText({required this.step});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: [
        step.label,
        if (step.done) 'completed' else if (step.active) 'in progress',
        if (step.date.isNotEmpty) step.date,
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.label,
            style: AppTextStyles.labelLg.copyWith(
              fontWeight: step.active
                  ? FontWeight.w700
                  : step.done
                      ? FontWeight.w600
                      : FontWeight.w500,
              color: step.upcoming
                  ? AppColors.textTertiary
                  : AppColors.textPrimary,
            ),
          ),
          if (step.date.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              step.date,
              style: AppTextStyles.bodySm.copyWith(
                color: step.active ? AppColors.accentDark : null,
                fontWeight: step.active ? FontWeight.w600 : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final TimelineStep step;
  const _Dot({required this.step});

  @override
  Widget build(BuildContext context) {
    const size = HhTimeline._dot;
    final Widget dot;
    if (step.done) {
      dot = Container(
        key: const ValueKey('done'),
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 13,
          color: AppColors.textOnPrimary,
        ),
      );
    } else if (step.active) {
      dot = const _PulsingDot(key: ValueKey('active'), size: size);
    } else {
      dot = Container(
        key: const ValueKey('upcoming'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.stroke, width: 1.5),
        ),
      );
    }
    // A step that completes while the screen is open (the detail polls)
    // swaps its dot with a small scale, rather than snapping.
    return AnimatedSwitcher(
      duration: AppMotion.base,
      switchInCurve: AppMotion.emphasized,
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: dot,
    );
  }
}

/// The current step: a white dot with a gold rim and centre, and a soft gold
/// ring that keeps breathing out from it. Holds still when the platform asks
/// for reduced motion.
class _PulsingDot extends StatefulWidget {
  final double size;
  const _PulsingDot({super.key, required this.size});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) {
              final t = Curves.easeOut.transform(_pulse.value);
              return Transform.scale(
                scale: 1 + 0.85 * t,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.32 * (1 - t)),
                  ),
                ),
              );
            },
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            alignment: Alignment.center,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hairline between two dots; fills top-down when the step above completes.
///
/// Painted rather than built from a `FractionallySizedBox`: the timeline rows
/// are sized with `IntrinsicHeight`, and a fractional box with a height
/// factor of 0 reports an infinite intrinsic height, which broke the layout
/// of the whole timeline (and everything below it).
class _Connector extends StatelessWidget {
  final bool filled;
  const _Connector({required this.filled});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: filled ? 1 : 0),
      duration: AppMotion.slow,
      curve: AppMotion.emphasized,
      builder: (_, v, _) => CustomPaint(
        size: const Size(2, 0),
        painter: _ConnectorPainter(v),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final double progress;
  const _ConnectorPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = AppColors.divider,
    );
    if (progress <= 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height * progress),
        r,
      ),
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) => old.progress != progress;
}
