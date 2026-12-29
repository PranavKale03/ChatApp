import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which chat background this phone uses, as an index into the theme's list.
class WallpaperPreference extends ValueNotifier<int> {
  WallpaperPreference() : super(0) {
    _load();
  }

  static const _key = 'wallpaper';
  final _preferences = SharedPreferencesAsync();

  Future<void> _load() async => value = await _preferences.getInt(_key) ?? 0;

  Future<void> choose(int index) {
    value = index;
    return _preferences.setInt(_key, index);
  }
}
