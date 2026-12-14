import 'package:flutter/animation.dart';

/// Motion tokens.
///
/// Motion in Carnet explains cause and effect — a button becomes the thing it
/// started (a loader, a tick), a photo grows into its page, a count drops into
/// the bag — and then gets out of the way. Three speeds and three curves cover
/// the app:
///
/// * things that enter use [emphasized] (fast start, long settle);
/// * things that leave use [exit] (they accelerate away);
/// * things that respond to a touch use [spring] (a small, damped overshoot).
///
/// Lists stagger by [stagger] per item, capped so long lists don't make the
/// last row wait.
class AppMotion {
  AppMotion._();

  /// Presses, toggles, chip selection.
  static const Duration fast = Duration(milliseconds: 160);

  /// Most state changes and reveals.
  static const Duration base = Duration(milliseconds: 280);

  /// Page-level entrances, sheets, hero moments.
  static const Duration slow = Duration(milliseconds: 460);

  /// Celebrations and morphs that tell a small story (pay → tick).
  static const Duration story = Duration(milliseconds: 720);

  /// Delay between consecutive items in a staggered entrance.
  static const Duration stagger = Duration(milliseconds: 40);

  /// Longest delay a staggered item waits, however far down the list it is.
  static const Duration maxStagger = Duration(milliseconds: 320);

  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve exit = Cubic(0.3, 0.0, 0.8, 0.15);

  /// A damped overshoot — presses releasing, badges landing.
  static const Curve spring = Cubic(0.34, 1.36, 0.64, 1.0);

  /// The gentler overshoot used for larger surfaces (sheets, cards).
  static const Curve settle = Cubic(0.22, 1.12, 0.36, 1.0);

  /// The delay for item [index] in a staggered entrance.
  static Duration staggerFor(int index, {Duration offset = Duration.zero}) {
    final d = stagger * index;
    return offset + (d > maxStagger ? maxStagger : d);
  }
}
