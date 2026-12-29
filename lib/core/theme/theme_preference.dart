import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light, dark, or whatever the phone uses. Remembered on this phone.
class ThemePreference extends ValueNotifier<ThemeMode> {
  ThemePreference([super.mode = ThemeMode.system]);

  static const _key = 'theme_mode';

  /// Read before the first frame, so the app never flashes the wrong theme.
  static Future<ThemePreference> load() async {
    try {
      final saved = await SharedPreferencesAsync().getString(_key);
      return ThemePreference(
        ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system,
      );
    } catch (_) {
      return ThemePreference();
    }
  }

  Future<void> choose(ThemeMode mode) {
    value = mode;
    return SharedPreferencesAsync().setString(_key, mode.name);
  }
}
