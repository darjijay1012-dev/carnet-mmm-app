import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Faint ruled lines with a gold margin rule, like a notebook page — Carnet's
/// quiet brand motif ("carnet" is French for notebook). Lay it over navy
/// surfaces (headers, hero cards) with [Positioned.fill].
class RuledPaper extends StatelessWidget {
  /// Distance between rules.
  final double spacing;

  /// Inset of the gold margin rule from the right edge; `null` hides it.
  final double? marginFromRight;

  const RuledPaper({super.key, this.spacing = 30, this.marginFromRight = 46});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          painter: _RulePainter(spacing: spacing, marginFromRight: marginFromRight),
        ),
      );
}

class _RulePainter extends CustomPainter {
  final double spacing;
  final double? marginFromRight;
  const _RulePainter({required this.spacing, this.marginFromRight});

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..strokeWidth = 1;
    for (var y = spacing + 4; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    if (marginFromRight != null) {
      final margin = Paint()
        ..color = AppColors.accent.withValues(alpha: 0.16)
        ..strokeWidth = 1.2;
      final x = size.width - marginFromRight!;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), margin);
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.spacing != spacing || old.marginFromRight != marginFromRight;
}
