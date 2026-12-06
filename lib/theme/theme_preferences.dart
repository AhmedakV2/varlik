import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemePreferences {
  ThemePreferences(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _key = 'theme_mode';

  Future<ThemeMode> load() async {
    final value = await _preferences.getString(_key);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> save(ThemeMode mode) => _preferences.setString(_key, mode.name);
}
