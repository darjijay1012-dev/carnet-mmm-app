import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_assets.dart';
import '../theme/app_colors.dart';
import 'carnet_wordmark.dart';

/// The Carnet MMM logo: the gold "CM" monogram on a navy disc — the same mark
/// as the launcher icon, Play Store listing, website and invoices.
///
/// [ring] adds a thin gold ring and a soft shadow, for placing the logo on a
/// navy or photographic background where the disc's edge would disappear.
class CarnetLogo extends StatelessWidget {
  const CarnetLogo({super.key, this.size = 48, this.ring = false});

  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(
      child: Image.asset(
        AppAssets.logo,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        // Never a broken-image box where the brand should be.
        errorBuilder: (_, __, ___) => _MonogramFallback(size: size),
      ),
    );
    return Semantics(
      label: 'Carnet MMM',
      image: true,
      child: ring
          ? Container(
              padding: EdgeInsets.all(size * 0.035),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: size * 0.25,
                    offset: Offset(0, size * 0.06),
                  ),
                ],
              ),
              child: image,
            )
          : image,
    );
  }
}

class _MonogramFallback extends StatelessWidget {
  const _MonogramFallback({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: AppColors.primary,
      shape: BoxShape.circle,
    ),
    child: Text(
      'CM',
      style: GoogleFonts.poppins(
        color: AppColors.accent,
        fontWeight: FontWeight.w600,
        fontSize: size * 0.38,
        height: 1,
      ),
    ),
  );
}

/// Logo + wordmark side by side — the app bar and compact brand headers.
class CarnetLockup extends StatelessWidget {
  const CarnetLockup({
    super.key,
    this.logoSize = 36,
    this.wordmarkSize = 24,
    this.color = AppColors.primary,
    this.gap = 10,
  });

  final double logoSize;
  final double wordmarkSize;
  final Color color;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CarnetLogo(size: logoSize),
      SizedBox(width: gap),
      Flexible(
        child: CarnetWordmark(size: wordmarkSize, color: color),
      ),
    ],
  );
}
