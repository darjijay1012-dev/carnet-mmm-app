import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Type scale.
///
/// UI text is set in Plus Jakarta Sans: tight tracking on the large sizes so
/// headlines feel set rather than typed, open tracking on the small caps
/// labels. The Carnet wordmark keeps its own Poppins setting (see
/// `CarnetWordmark`) — it is the logo, not UI text. Prices use tabular figures
/// so totals line up in summaries.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _jakarta({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    double height = 1.35,
    double letterSpacing = 0,
    List<FontFeature>? features,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontFeatures: features,
      );

  static const _tabular = [FontFeature.tabularFigures()];

  /// The base text theme the app's [ThemeData] is built on.
  static TextTheme textTheme(TextTheme base) =>
      GoogleFonts.plusJakartaSansTextTheme(base);

  // ── Display ─────────────────────────────────────────────────────────────
  /// Hero headlines on the navy header and success screens.
  static final TextStyle headline = _jakarta(
    size: 30,
    weight: FontWeight.w800,
    height: 1.12,
    letterSpacing: -1.0,
  );

  static final TextStyle displayXl = _jakarta(
    size: 28,
    weight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.8,
  );

  static final TextStyle displayLg = _jakarta(
    size: 24,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.6,
  );

  static final TextStyle displayMd = _jakarta(
    size: 20,
    weight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.4,
  );

  // ── Title ───────────────────────────────────────────────────────────────
  static final TextStyle titleLg = _jakarta(
    size: 18,
    weight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.3,
  );

  static final TextStyle titleMd = _jakarta(
    size: 16,
    weight: FontWeight.w600,
    height: 1.35,
    letterSpacing: -0.2,
  );

  // ── Body ────────────────────────────────────────────────────────────────
  static final TextStyle bodyLg = _jakarta(
    size: 15,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.55,
  );

  static final TextStyle bodyMd = _jakarta(
    size: 14,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  static final TextStyle bodySm = _jakarta(
    size: 12,
    weight: FontWeight.w400,
    color: AppColors.textTertiary,
    height: 1.45,
  );

  // ── Label ───────────────────────────────────────────────────────────────
  static final TextStyle labelLg = _jakarta(
    size: 14,
    weight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.1,
  );

  static final TextStyle labelMd = _jakarta(
    size: 12,
    weight: FontWeight.w500,
    height: 1.3,
  );

  /// Small caps over-line: brand names, section kickers ("DELIVERING TO").
  static final TextStyle eyebrow = _jakarta(
    size: 10.5,
    weight: FontWeight.w700,
    color: AppColors.textTertiary,
    height: 1.2,
    letterSpacing: 0.9,
  );

  /// Button labels.
  static final TextStyle button = _jakarta(
    size: 15,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.1,
  );

  // ── Price ───────────────────────────────────────────────────────────────
  static final TextStyle priceLg = _jakarta(
    size: 22,
    weight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.5,
    features: _tabular,
  );

  static final TextStyle priceMd = _jakarta(
    size: 16,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.2,
    features: _tabular,
  );

  static final TextStyle priceStrikethrough = _jakarta(
    size: 13,
    weight: FontWeight.w500,
    color: AppColors.textTertiary,
    features: _tabular,
  ).copyWith(
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.textTertiary,
  );

  static final TextStyle priceXl = _jakarta(
    size: 26,
    weight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.8,
    features: _tabular,
  );

  // ── Monospace (codes, AWBs, order numbers) ──────────────────────────────
  static final TextStyle mono = GoogleFonts.jetBrainsMono(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    height: 1.3,
  );
}
