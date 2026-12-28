import 'package:shared_preferences/shared_preferences.dart';

/// Small device-local settings store for calculator inputs and utility state.
abstract final class LocalPreferences {
  static final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  static Future<String?> getString(String key) => _preferences.getString(key);

  static Future<int?> getInt(String key) => _preferences.getInt(key);

  static Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);

  static Future<void> setInt(String key, int value) =>
      _preferences.setInt(key, value);

  static Future<void> clear() => _preferences.clear();
}
