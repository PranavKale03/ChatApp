import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether this phone has been through the first-start screens.
class IntroPreference extends ValueNotifier<bool> {
  IntroPreference({bool isSeen = false}) : super(isSeen);

  static const _key = 'intro_seen';

  /// Read before the first frame, so the wrong screen never flashes up.
  static Future<IntroPreference> load() async {
    try {
      return IntroPreference(
        isSeen: await SharedPreferencesAsync().getBool(_key) ?? false,
      );
    } catch (_) {
      return IntroPreference();
    }
  }

  Future<void> finish() {
    value = true;
    return SharedPreferencesAsync().setBool(_key, true);
  }
}
