import 'package:hive_flutter/hive_flutter.dart';

/// One Hive box for cross-cutting first-launch / preference flags.
///
/// Survives reinstalls only on iOS (Hive lives in app-support); on Android it's
/// cleared with app data, which is exactly what we want for `hasSeenOnboarding`.
class AppPrefs {
  static const String _box = 'hh_prefs';
  static const String _kHasSeenOnboarding = 'has_seen_onboarding';

  static Box<dynamic>? _cached;

  static Future<void> init() async {
    await Hive.initFlutter();
    _cached ??= await Hive.openBox<dynamic>(_box);
  }

  static Box<dynamic> get _b {
    final b = _cached;
    if (b == null) {
      throw StateError('AppPrefs.init() must be called before use');
    }
    return b;
  }

  static bool get hasSeenOnboarding =>
      _b.get(_kHasSeenOnboarding, defaultValue: false) as bool;

  static Future<void> markOnboardingSeen() =>
      _b.put(_kHasSeenOnboarding, true);
}
