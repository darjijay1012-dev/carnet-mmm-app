import 'package:flutter/material.dart';

/// Carnet colour tokens — "ink on paper, under glass".
///
/// The brand trio is fixed: Navy `#1C2951` is the ink, Gold `#E8A020` is the
/// brass nib, and Beige `#F5F3EF` is the paper. Everything else is derived:
/// neutrals lean warm (towards the paper, never a cold grey), shadows are
/// ink-tinted, and glass is white or ink at partial opacity so whatever moves
/// beneath it reads through.
///
/// Gold is an accent, not a fill: one small brass moment per screen (the
/// wordmark, an active marker, a rating) keeps it precious.
class AppColors {
  AppColors._();

  // ── Brand ───────────────────────────────────────────────────────────────
  /// Ink — primary actions, hero surfaces, selected states.
  static const Color primary = Color(0xFF1C2951);

  /// A lifted ink for the lit edge of gradients and hover states.
  static const Color primaryLight = Color(0xFF2C3D72);

  /// Deep ink: the shadowed end of navy surfaces and pressed states.
  static const Color primaryDeep = Color(0xFF111934);

  /// The faintest ink wash — selected rows, quiet info surfaces.
  static const Color primarySurface = Color(0xFFE8EBF3);

  /// Brass — the wordmark, active markers, ratings, celebration.
  static const Color accent = Color(0xFFE8A020);
  static const Color accentLight = Color(0xFFFCEFD3);

  /// Gold that holds contrast on paper: eyebrows, links, prices on light.
  static const Color accentDark = Color(0xFFA9700F);
  static const Color accentSurface = Color(0xFFFAF2E2);

  // ── Paper & surfaces ────────────────────────────────────────────────────
  /// The paper canvas every screen sits on.
  static const Color background = Color(0xFFF5F3EF);
  static const Color surface = Color(0xFFFFFFFF);

  /// Recessed fills: inputs at rest, segmented tracks, quiet chips.
  static const Color surfaceVariant = Color(0xFFEDEAE4);

  /// A half-step above the canvas, for nested groups on white.
  static const Color surface3 = Color(0xFFF9F8F5);

  /// The tile a product photo sits on — a shade under the paper, so white
  /// pack shots still read as objects rather than holes.
  static const Color tile = Color(0xFFEFECE6);

  // ── Text (ink) ──────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF131A30);
  static const Color textSecondary = Color(0xFF5A5F70);
  static const Color textTertiary = Color(0xFF979AA5);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFF131A30);

  /// Secondary text on navy surfaces.
  static const Color textOnPrimaryMuted = Color(0xB3FFFFFF);

  // ── Semantic ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF2D9B4E);
  static const Color successSurface = Color(0xFFE5F2E8);
  static const Color warning = Color(0xFFF59E0B);

  /// Warning text and icons on light surfaces (amber alone is too faint).
  static const Color warningDark = Color(0xFFAD6500);
  static const Color warningSurface = Color(0xFFFCF1DD);
  static const Color error = Color(0xFFE63946);
  static const Color errorSurface = Color(0xFFFBE7E8);

  // ── Lines ───────────────────────────────────────────────────────────────
  /// Hairlines between rows and around cards.
  static const Color divider = Color(0xFFE8E4DC);
  static const Color stroke = Color(0xFFD7D2C8);
  static const Color shimmerBase = Color(0xFFEBE8E1);
  static const Color shimmerHighlight = Color(0xFFF8F6F2);

  // ── Glass ───────────────────────────────────────────────────────────────
  /// Frosted white glass: the tab dock, sheets, buttons over photos.
  static const Color glassFill = Color(0xB8FFFFFF);
  static const Color glassFillStrong = Color(0xE0FFFFFF);

  /// The bright top edge every light glass surface catches.
  static const Color glassBorder = Color(0xB3FFFFFF);

  /// Glass laid over navy: controls on the header and hero surfaces.
  static const Color glassOnNavy = Color(0x1AFFFFFF);
  static const Color glassOnNavyBorder = Color(0x26FFFFFF);

  /// Paper-tinted frost for pinned headers and sticky bars on the canvas.
  static const Color glassCanvas = Color(0xD6F5F3EF);

  /// Ink glass: the "Paid" island, toasts, the dark dock variant.
  static const Color glassInk = Color(0xE6131A30);

  // ── Shadows (ink-tinted, never black) ───────────────────────────────────
  static const Color shadowSoft = Color(0x0D1C2951);
  static const Color shadowMedium = Color(0x1A1C2951);
  static const Color shadowStrong = Color(0x2E1C2951);

  // ── Pastel tints (category tiles) ───────────────────────────────────────
  static const Color tintCream = Color(0xFFF4EAD6);
  static const Color tintMint = Color(0xFFE1EFE6);
  static const Color tintLilac = Color(0xFFE7E4F1);
  static const Color tintSky = Color(0xFFDFE8F3);
  static const Color tintPeach = Color(0xFFF5E4D8);
  static const Color tintSage = Color(0xFFE4EADD);
  static const Color tintSand = Color(0xFFEFE8DA);
  static const Color tintRose = Color(0xFFF3E0E3);
  static const Color tintUnread = Color(0xFFFDF6E6);

  // ── Placeholder fills ───────────────────────────────────────────────────
  static const Color placeholderA = Color(0xFFF0EDE7);
  static const Color placeholderB = Color(0xFFE7E3DA);
  static const Color placeholderCreamA = Color(0xFFF4EAD6);
  static const Color placeholderCreamB = Color(0xFFEBDDC1);

  // ── Overlays ────────────────────────────────────────────────────────────
  static const Color overlay50 = Color(0x80000000);
  static const Color overlay30 = Color(0x4D000000);

  /// Modal scrim: ink, not black, so the page dims rather than dies.
  static const Color scrim = Color(0x59111934);

  // ── Gradients ───────────────────────────────────────────────────────────
  /// Navy header and hero surfaces, top → bottom. Lit from above, like a
  /// desk under a lamp.
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF26376D), primary, Color(0xFF151F40)],
    stops: [0, 0.5, 1],
  );

  /// The ink button: a whisper of light on the top half gives it a pressed,
  /// lacquered feel instead of a flat slab.
  static const LinearGradient inkButton = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2A3A6C), primary],
  );

  /// The photo stage on product detail: paper lit from the top.
  static const LinearGradient stage = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF9F8F5), Color(0xFFECE8E1)],
  );

  /// The brass highlight used for the tiny gold moments.
  static const LinearGradient brass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2B640), accent, Color(0xFFCF8A12)],
  );
}
