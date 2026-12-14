import 'package:flutter/material.dart';

/// Carnet colour tokens.
///
/// The brand trio is fixed — Navy `#1C2951`, Gold `#E8A020` and the warm
/// paper Beige `#F5F3EF` — and everything else is derived from it: neutrals
/// are warm (they lean towards the beige, never cold grey), shadows are
/// navy-tinted, and glass surfaces are white or navy at partial opacity so the
/// canvas reads through them.
class AppColors {
  AppColors._();

  // ── Brand ───────────────────────────────────────────────────────────────
  // Primary — Navy
  static const Color primary = Color(0xFF1C2951);
  static const Color primaryLight = Color(0xFF2D4070);

  /// The bottom of the navy header gradient and pressed states.
  static const Color primaryDeep = Color(0xFF131C3B);
  static const Color primarySurface = Color(0xFFE9ECF4);

  // Accent — Gold
  static const Color accent = Color(0xFFE8A020);
  static const Color accentLight = Color(0xFFFFF1D2);
  static const Color accentDark = Color(0xFFB9780D);
  static const Color accentSurface = Color(0xFFFBF3E2);

  // ── Canvas & surfaces ───────────────────────────────────────────────────
  /// The paper canvas every screen sits on.
  static const Color background = Color(0xFFF5F3EF);
  static const Color surface = Color(0xFFFFFFFF);

  /// Recessed fills: inputs at rest, segmented controls, quiet tiles.
  static const Color surfaceVariant = Color(0xFFEDEAE3);
  static const Color surface3 = Color(0xFFFAF9F6);

  /// The tile a product photo sits on.
  static const Color tile = Color(0xFFFFFFFF);

  // ── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF141A30);
  static const Color textSecondary = Color(0xFF5A5F72);
  static const Color textTertiary = Color(0xFF979BA8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFF141A30);

  // ── Semantic ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF2D9B4E);
  static const Color successSurface = Color(0xFFE6F3EA);
  static const Color warning = Color(0xFFF59E0B);

  /// Warning text and icons on light surfaces (amber alone is too faint).
  static const Color warningDark = Color(0xFFB86E00);
  static const Color warningSurface = Color(0xFFFDF3E1);
  static const Color error = Color(0xFFE63946);
  static const Color errorSurface = Color(0xFFFCE8E9);

  // ── Lines ───────────────────────────────────────────────────────────────
  /// Hairlines between rows and around cards.
  static const Color divider = Color(0xFFE9E5DD);
  static const Color stroke = Color(0xFFD9D4CA);
  static const Color shimmerBase = Color(0xFFECE9E2);
  static const Color shimmerHighlight = Color(0xFFF7F5F1);

  // ── Glass ───────────────────────────────────────────────────────────────
  /// Frosted light glass: nav dock, sticky bars, floating buttons on photos.
  static const Color glassFill = Color(0xC7FFFFFF);
  static const Color glassFillStrong = Color(0xE6FFFFFF);
  static const Color glassBorder = Color(0x99FFFFFF);

  /// Glass laid over the navy header.
  static const Color glassOnNavy = Color(0x1FFFFFFF);
  static const Color glassOnNavyBorder = Color(0x29FFFFFF);

  /// Canvas-tinted glass for pinned headers on paper backgrounds.
  static const Color glassCanvas = Color(0xD9F5F3EF);

  // ── Shadows (navy-tinted, never black) ──────────────────────────────────
  static const Color shadowSoft = Color(0x0F1C2951);
  static const Color shadowMedium = Color(0x1A1C2951);
  static const Color shadowStrong = Color(0x2E1C2951);

  // ── Pastel tints (category tiles) ───────────────────────────────────────
  static const Color tintCream = Color(0xFFF6EBD5);
  static const Color tintMint = Color(0xFFE2F1E8);
  static const Color tintLilac = Color(0xFFE9E5F3);
  static const Color tintSky = Color(0xFFE0EAF5);
  static const Color tintPeach = Color(0xFFF7E5D9);
  static const Color tintSage = Color(0xFFE6ECDF);
  static const Color tintSand = Color(0xFFF0E9DB);
  static const Color tintRose = Color(0xFFF4E1E4);
  static const Color tintUnread = Color(0xFFFFF8E8);

  // ── Placeholder fills ───────────────────────────────────────────────────
  static const Color placeholderA = Color(0xFFF1EEE8);
  static const Color placeholderB = Color(0xFFE9E5DC);
  static const Color placeholderCreamA = Color(0xFFF6EBD5);
  static const Color placeholderCreamB = Color(0xFFEEDFC2);

  // ── Overlays ────────────────────────────────────────────────────────────
  static const Color overlay50 = Color(0x80000000);
  static const Color overlay30 = Color(0x4D000000);
  static const Color scrim = Color(0x66131C3B);

  /// Navy header gradient, top → bottom.
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF24346A), primary, primaryDeep],
    stops: [0, 0.55, 1],
  );
}
