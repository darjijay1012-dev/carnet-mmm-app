import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 4-pt spacing scale.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double giant = 48;
  static const double massive = 64;

  /// Horizontal page gutter.
  static const double gutter = 20;

  /// Vertical rhythm between the major sections of a page.
  static const double section = 28;
}

/// Corner radii. Controls are 12–14, cards 18, sheets 28. Nested shapes step
/// down by their inset so curves stay concentric — a photo inset 4 px inside
/// an 18 px card gets 14.
class AppRadius {
  AppRadius._();

  static const double xs = 8;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 14;
  static const double xl = 18;
  static const double xxl = 22;
  static const double sheet = 28;
  static const double full = 100;
}

/// Elevation, expressed as ink-tinted shadows. Cards on paper rely on a
/// hairline; shadows are for things that genuinely float.
class AppShadows {
  AppShadows._();

  /// Resting cards and tiles that sit slightly proud of the paper.
  static const List<BoxShadow> soft = [
    BoxShadow(color: AppColors.shadowSoft, blurRadius: 16, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x081C2951), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// Floating controls: glass buttons over photos, the dock, pills.
  static const List<BoxShadow> float = [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 28,
      offset: Offset(0, 12),
      spreadRadius: -8,
    ),
    BoxShadow(color: Color(0x0A1C2951), blurRadius: 3, offset: Offset(0, 1)),
  ];

  /// A card lifted off a navy surface (order card on the success screen).
  static const List<BoxShadow> lift = [
    BoxShadow(
      color: Color(0x33111934),
      blurRadius: 40,
      offset: Offset(0, 18),
      spreadRadius: -12,
    ),
  ];

  /// Raised ink CTAs.
  static const List<BoxShadow> cta = [
    BoxShadow(
      color: Color(0x381C2951),
      blurRadius: 20,
      offset: Offset(0, 10),
      spreadRadius: -8,
    ),
  ];

  static const List<BoxShadow> none = [];
}
