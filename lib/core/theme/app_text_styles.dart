import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Type system.
///
/// Two voices, used with discipline:
///
/// * **Inter** carries the interface — every label, price, row and button.
///   Large sizes are tracked tight so they read as set type; small caps
///   over-lines are tracked open. Prices use tabular figures so columns of
///   money line up.
/// * **Fraunces**, a soft old-style serif, is the editorial voice — the one
///   big headline on a screen (the home greeting, a success moment, an empty
///   state, a large page title). It is what makes Carnet feel like paper and
///   ink rather than a template; it never appears below 22 px or in a row.
///
/// JetBrains Mono sets machine strings — order numbers, AWBs, coupon codes.
/// The Carnet wordmark keeps its own Poppins setting (see `CarnetWordmark`);
/// it is the logo, not text.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _inter({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    double height = 1.35,
    double letterSpacing = 0,
    List<FontFeature>? features,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontFeatures: features,
      );

  static TextStyle _serif({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.textPrimary,
    double height = 1.08,
    double letterSpacing = -0.6,
  }) =>
      GoogleFonts.fraunces(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static const _tabular = [FontFeature.tabularFigures()];

  /// The base text theme the app's [ThemeData] is built on.
  static TextTheme textTheme(TextTheme base) => GoogleFonts.interTextTheme(base);

  // ── Editorial (Fraunces) ────────────────────────────────────────────────
  /// The one hero headline on a screen: home header, success, onboarding.
  static final TextStyle headline = _serif(
    size: 34,
    height: 1.04,
    letterSpacing: -1.1,
  );

  /// Large page titles (tab roots) and celebratory moments.
  static final TextStyle displayXl = _serif(
    size: 30,
    height: 1.08,
    letterSpacing: -0.9,
  );

  /// Empty and error state titles, sheet heroes.
  static final TextStyle displayLg = _serif(
    size: 24,
    height: 1.12,
    letterSpacing: -0.6,
  );

  /// An italic serif, for the single emphasised word inside a headline.
  static TextStyle serifItalic(TextStyle base) => GoogleFonts.fraunces(
        textStyle: base,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
      );

  // ── Display (Inter) ─────────────────────────────────────────────────────
  /// Section-level headings and sheet titles.
  static final TextStyle displayMd = _inter(
    size: 20,
    weight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.5,
  );

  // ── Title ───────────────────────────────────────────────────────────────
  static final TextStyle titleLg = _inter(
    size: 17,
    weight: FontWeight.w700,
    height: 1.3,
    letterSpacing: -0.35,
  );

  static final TextStyle titleMd = _inter(
    size: 15.5,
    weight: FontWeight.w600,
    height: 1.35,
    letterSpacing: -0.2,
  );

  // ── Body ────────────────────────────────────────────────────────────────
  static final TextStyle bodyLg = _inter(
    size: 15,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.55,
    letterSpacing: -0.1,
  );

  static final TextStyle bodyMd = _inter(
    size: 14,
    weight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
    letterSpacing: -0.05,
  );

  static final TextStyle bodySm = _inter(
    size: 12,
    weight: FontWeight.w400,
    color: AppColors.textTertiary,
    height: 1.45,
  );

  // ── Label ───────────────────────────────────────────────────────────────
  static final TextStyle labelLg = _inter(
    size: 14,
    weight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.15,
  );

  static final TextStyle labelMd = _inter(
    size: 12,
    weight: FontWeight.w500,
    height: 1.3,
  );

  /// Small caps over-line: brand names, section kickers ("DELIVERING TO").
  static final TextStyle eyebrow = _inter(
    size: 10.5,
    weight: FontWeight.w700,
    color: AppColors.textTertiary,
    height: 1.2,
    letterSpacing: 0.9,
  );

  /// Button labels.
  static final TextStyle button = _inter(
    size: 15,
    weight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.15,
  );

  // ── Price ───────────────────────────────────────────────────────────────
  static final TextStyle priceXl = _inter(
    size: 26,
    weight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.9,
    features: _tabular,
  );

  static final TextStyle priceLg = _inter(
    size: 21,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.6,
    features: _tabular,
  );

  static final TextStyle priceMd = _inter(
    size: 15,
    weight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.25,
    features: _tabular,
  );

  static final TextStyle priceStrikethrough = _inter(
    size: 12.5,
    weight: FontWeight.w500,
    color: AppColors.textTertiary,
    features: _tabular,
  ).copyWith(
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.textTertiary,
  );

  // ── Monospace (codes, AWBs, order numbers) ──────────────────────────────
  static final TextStyle mono = GoogleFonts.jetBrainsMono(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    height: 1.3,
  );
}
