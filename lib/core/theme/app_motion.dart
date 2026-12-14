import 'package:flutter/animation.dart';

/// Motion tokens.
///
/// Three speeds and two curves cover the whole app. Things that enter use the
/// decelerating [emphasized] curve (fast start, long settle); things that
/// leave use [exit]. Lists stagger by [stagger] per item, capped so long
/// lists don't make the last row wait.
class AppMotion {
  AppMotion._();

  /// Presses, toggles, chip selection.
  static const Duration fast = Duration(milliseconds: 160);

  /// Most state changes and reveals.
  static const Duration base = Duration(milliseconds: 280);

  /// Page-level entrances, sheets, hero moments.
  static const Duration slow = Duration(milliseconds: 460);

  /// Delay between consecutive items in a staggered entrance.
  static const Duration stagger = Duration(milliseconds: 45);

  /// Longest delay a staggered item waits, however far down the list it is.
  static const Duration maxStagger = Duration(milliseconds: 360);

  static const Curve emphasized = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve exit = Cubic(0.3, 0.0, 0.8, 0.15);
  static const Curve spring = Curves.easeOutBack;

  /// The delay for item [index] in a staggered entrance.
  static Duration staggerFor(int index, {Duration offset = Duration.zero}) {
    final d = stagger * index;
    return offset + (d > maxStagger ? maxStagger : d);
  }
}
