import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class HhConfetti extends StatefulWidget {
  final Duration duration;
  final int particleCount;
  final bool play;

  const HhConfetti({
    super.key,
    this.duration = const Duration(milliseconds: 3500),
    this.particleCount = 70,
    this.play = true,
  });

  @override
  State<HhConfetti> createState() => _HhConfettiState();
}

class _HhConfettiState extends State<HhConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  // Brand-only palette: gold, navy, paper and a touch of success green.
  static const _palette = <Color>[
    AppColors.accent,
    AppColors.accent,
    Color(0xFFF6C870),
    AppColors.primary,
    AppColors.primaryLight,
    Color(0xFFFFFFFF),
    AppColors.success,
  ];

  @override
  void initState() {
    super.initState();
    final rnd = math.Random();
    _particles = List.generate(
      widget.particleCount,
      (_) => _Particle.random(rnd, _palette),
    );
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.play) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant HhConfetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              t: _controller.value,
              particles: _particles,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  final double xStart;
  final double xDrift;
  final double yStart;
  final double size;
  final double rotationStart;
  final double rotationSpeed;
  final double fallSpeed;
  final double delay;
  final Color color;
  final bool isRect;

  _Particle({
    required this.xStart,
    required this.xDrift,
    required this.yStart,
    required this.size,
    required this.rotationStart,
    required this.rotationSpeed,
    required this.fallSpeed,
    required this.delay,
    required this.color,
    required this.isRect,
  });

  factory _Particle.random(math.Random rnd, List<Color> palette) {
    return _Particle(
      xStart: rnd.nextDouble(),
      xDrift: (rnd.nextDouble() - 0.5) * 0.4,
      yStart: -0.05 - rnd.nextDouble() * 0.2,
      size: 6 + rnd.nextDouble() * 8,
      rotationStart: rnd.nextDouble() * math.pi * 2,
      rotationSpeed: (rnd.nextDouble() - 0.5) * 8,
      fallSpeed: 0.9 + rnd.nextDouble() * 0.5,
      delay: rnd.nextDouble() * 0.3,
      color: palette[rnd.nextInt(palette.length)],
      isRect: rnd.nextBool(),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  final List<_Particle> particles;

  _ConfettiPainter({required this.t, required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;

      final x = (p.xStart + p.xDrift * local) * size.width;
      final y = (p.yStart + p.fallSpeed * local * 1.2) * size.height;
      if (y > size.height + 20) continue;

      final rotation = p.rotationStart + p.rotationSpeed * local;
      final fade = local < 0.85 ? 1.0 : (1 - (local - 0.85) / 0.15);

      paint.color = p.color.withValues(alpha: fade.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      if (p.isRect) {
        canvas.drawRect(
          Rect.fromCenter(
              center: Offset.zero, width: p.size, height: p.size * 0.5),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, p.size * 0.35, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}
