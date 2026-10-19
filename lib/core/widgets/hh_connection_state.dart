import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_button.dart';

/// Why a screen has nothing to show.
enum ConnectionIssue {
  /// The device has no usable internet.
  offline,

  /// We reached the server but it could not answer (5xx, timeout).
  serverDown,
}

/// Full-screen "we couldn't load this" state, used wherever a screen would
/// otherwise render blank.
///
/// It is deliberately friendly rather than diagnostic: the customer is told
/// their cart and orders are safe, given one obvious action, and shown a
/// branded animation instead of an error glyph. Nothing technical reaches the
/// screen — no status codes, no exception text.
///
/// The illustration reacts to a tap (the signal arcs "ping" outward), which
/// gives people something to do while they wait for a flaky connection.
/// Honours the platform's reduced-motion setting and works in both
/// orientations.
class HhConnectionState extends StatefulWidget {
  final ConnectionIssue issue;

  /// Called when the customer asks to retry. Should complete when the retry
  /// finishes so the button can stop spinning.
  final Future<void> Function() onRetry;

  /// Shown under the heading when the screen can explain more (e.g. which
  /// section failed). Keep it human.
  final String? detail;

  const HhConnectionState({
    super.key,
    required this.onRetry,
    this.issue = ConnectionIssue.offline,
    this.detail,
  });

  @override
  State<HhConnectionState> createState() => _HhConnectionStateState();
}

class _HhConnectionStateState extends State<HhConnectionState>
    with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _ping = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _retrying = false;
  bool _recovered = false;

  @override
  void initState() {
    super.initState();
    _idle.repeat();
  }

  @override
  void dispose() {
    _idle.dispose();
    _ping.dispose();
    super.dispose();
  }

  void _poke() {
    if (_ping.isAnimating) return;
    _ping.forward(from: 0);
  }

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    _ping.forward(from: 0);
    try {
      await widget.onRetry();
      if (!mounted) return;
      // The caller rebuilds on success, but a brief confirmation stops the
      // screen from looking like nothing happened when it recovers instantly.
      setState(() => _recovered = true);
      await Future<void>.delayed(const Duration(milliseconds: 700));
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Respect "remove animations" in system accessibility settings.
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion && _idle.isAnimating) _idle.stop();
    if (!reduceMotion && !_idle.isAnimating) _idle.repeat();

    final offline = widget.issue == ConnectionIssue.offline;
    final heading = _recovered
        ? 'Back online'
        : offline
            ? "You're offline"
            : 'Having trouble reaching the store';
    final body = _recovered
        ? 'Loading the latest…'
        : offline
            ? 'Your cart and orders are safe. Reconnect and pick up where you left off.'
            : "This is on us, not you. Give it a moment and try again.";

    return LayoutBuilder(
      builder: (context, constraints) {
        // Landscape and short screens get a side-by-side layout so the button
        // never falls below the fold.
        final wide = constraints.maxWidth > constraints.maxHeight &&
            constraints.maxHeight < 520;
        final art = _Illustration(
          idle: _idle,
          ping: _ping,
          recovered: _recovered,
          reduceMotion: reduceMotion,
          onTap: _poke,
        );
        final copy = _Copy(
          heading: heading,
          body: body,
          detail: widget.detail,
          recovered: _recovered,
          retrying: _retrying,
          onRetry: _retry,
        );

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: wide
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      art,
                      const SizedBox(width: AppSpacing.xl),
                      Flexible(child: copy),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [art, const SizedBox(height: AppSpacing.xl), copy],
                  ),
          ),
        );
      },
    );
  }
}

class _Copy extends StatelessWidget {
  final String heading;
  final String body;
  final String? detail;
  final bool recovered;
  final bool retrying;
  final Future<void> Function() onRetry;

  const _Copy({
    required this.heading,
    required this.body,
    required this.detail,
    required this.recovered,
    required this.retrying,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            heading,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLg.copyWith(
              fontSize: 20,
              color: recovered ? AppColors.success : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(fontSize: 13.5, height: 1.5),
          ),
          if (detail != null) ...[
            const SizedBox(height: 6),
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(fontSize: 11.5),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: 200,
            child: AppButton(
              key: const Key('connection_retry_btn'),
              label: retrying ? 'Checking…' : 'Try again',
              isLoading: retrying,
              onTap: retrying ? null : () => onRetry(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AnimatedOpacity(
            opacity: retrying ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Text(
              'Checking your connection…',
              style: AppTextStyles.bodySm.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wifi arcs that fade and pulse, with a paper plane drifting underneath.
/// Tapping sends a ping outward through the arcs.
class _Illustration extends StatelessWidget {
  final AnimationController idle;
  final AnimationController ping;
  final bool recovered;
  final bool reduceMotion;
  final VoidCallback onTap;

  const _Illustration({
    required this.idle,
    required this.ping,
    required this.recovered,
    required this.reduceMotion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Connection illustration. Tap to check again.',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 190,
          height: 170,
          child: AnimatedBuilder(
            animation: Listenable.merge([idle, ping]),
            builder: (context, _) => CustomPaint(
              painter: _SignalPainter(
                t: reduceMotion ? 0.35 : idle.value,
                ping: ping.value,
                recovered: recovered,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignalPainter extends CustomPainter {
  /// Idle loop position, 0..1.
  final double t;

  /// Ping progress, 0..1 (0 and 1 both mean "not pinging").
  final double ping;
  final bool recovered;

  _SignalPainter({required this.t, required this.ping, required this.recovered});

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.72);
    final accent = recovered ? AppColors.success : AppColors.accent;

    // Three arcs, each fading in turn so the signal reads as "searching".
    for (var i = 0; i < 3; i++) {
      final radius = 26.0 + i * 24;
      // Stagger each arc a third of the loop apart.
      final phase = (t + i / 3) % 1.0;
      // Fade in quickly, hold, fade out — a sine gives that shape cheaply.
      var opacity = math.sin(phase * math.pi).clamp(0.0, 1.0) * 0.85 + 0.15;

      // A ping sweeps outward, briefly lighting each arc as it passes.
      if (ping > 0 && ping < 1) {
        final wave = 1 - ((ping * 3 - i).abs()).clamp(0.0, 1.0);
        opacity = math.min(1.0, opacity + wave * 0.9);
      }

      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: radius),
        math.pi * 1.25,
        math.pi * 0.5,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5
          ..color = accent.withValues(alpha: opacity * (recovered ? 1 : 0.9)),
      );
    }

    // The emitter dot at the base of the arcs.
    canvas.drawCircle(
      origin,
      6,
      Paint()..color = AppColors.primary,
    );

    // A slash across the arcs while offline; it retracts as the ping lands so
    // the illustration feels like it is trying to reconnect.
    if (!recovered) {
      final retract = ping > 0 && ping < 1 ? 1 - math.sin(ping * math.pi) : 1.0;
      if (retract > 0.02) {
        final a = origin + const Offset(-46, -62);
        final b = Offset.lerp(a, origin + const Offset(46, 4), retract)!;
        canvas.drawLine(
          a,
          b,
          Paint()
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round
            ..color = AppColors.error.withValues(alpha: 0.85 * retract),
        );
      }
    }

    _paintPlane(canvas, size);
  }

  /// A small paper plane bobbing along under the signal.
  void _paintPlane(Canvas canvas, Size size) {
    final drift = math.sin(t * math.pi * 2);
    final centre = Offset(
      size.width * 0.5 + drift * 16,
      size.height * 0.94 + math.cos(t * math.pi * 2) * 4,
    );

    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(drift * 0.18);

    final body = Path()
      ..moveTo(-13, -6)
      ..lineTo(14, 0)
      ..lineTo(-13, 6)
      ..lineTo(-9, 0)
      ..close();
    canvas.drawPath(
      body,
      Paint()..color = AppColors.primary.withValues(alpha: 0.9),
    );
    // Folded wing, a shade lighter so the plane reads as paper.
    final wing = Path()
      ..moveTo(-13, -6)
      ..lineTo(-9, 0)
      ..lineTo(14, 0)
      ..close();
    canvas.drawPath(wing, Paint()..color = AppColors.primaryLight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SignalPainter old) =>
      old.t != t || old.ping != ping || old.recovered != recovered;
}

/// Slim banner for screens that *do* have cached data to show.
///
/// Blocking the whole screen when we can still render saved orders would be
/// worse than a quiet notice, so this sits above the content instead.
class HhOfflineBanner extends StatelessWidget {
  final String message;
  const HhOfflineBanner({
    super.key,
    this.message = 'Offline, showing saved data',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 8,
      ),
      color: AppColors.warningSurface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 14, color: AppColors.warning),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 11.5,
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
