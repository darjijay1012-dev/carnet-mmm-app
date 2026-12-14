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
}

/// Corner radii. Generous and consistent: controls are 14–16, cards 20,
/// sheets 28. Nested shapes step down by their inset so curves stay parallel.
class AppRadius {
  AppRadius._();

  static const double xs = 8;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double sheet = 28;
  static const double full = 100;
}

/// Elevation, expressed as navy-tinted shadows. Cards rely mostly on a
/// hairline; shadows are for things that genuinely float.
class AppShadows {
  AppShadows._();

  /// Resting cards and tiles.
  static const List<BoxShadow> soft = [
    BoxShadow(color: AppColors.shadowSoft, blurRadius: 18, offset: Offset(0, 6)),
  ];

  /// Floating controls: glass buttons over photos, the nav dock.
  static const List<BoxShadow> float = [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 30,
      offset: Offset(0, 12),
      spreadRadius: -6,
    ),
  ];

  /// Raised navy CTAs.
  static const List<BoxShadow> cta = [
    BoxShadow(
      color: Color(0x401C2951),
      blurRadius: 22,
      offset: Offset(0, 10),
      spreadRadius: -8,
    ),
  ];

  static const List<BoxShadow> none = [];
}
