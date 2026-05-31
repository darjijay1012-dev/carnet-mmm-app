import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// The Carnet wordmark: "Carnet" in Poppins SemiBold immediately followed by
/// "MMM" in Poppins Regular at half the size, both sharing the same baseline.
///
/// Wordmark only — no icon. Use gold ([AppColors.accent]) on navy backgrounds
/// and navy ([AppColors.primary]) on white/light backgrounds via [color].
/// [size] is the font size of the main "Carnet" word; "MMM" renders at
/// [size] / 2 (e.g. 40/20 on the splash, 28/14 in the app bar).
class CarnetWordmark extends StatelessWidget {
  const CarnetWordmark({
    super.key,
    this.size = 28,
    this.color = AppColors.accent,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Carnet',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: size,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          TextSpan(
            text: 'MMM',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w400,
              fontSize: size / 2,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
