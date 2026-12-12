import 'package:shared_preferences/shared_preferences.dart';

/// Фасад над [SharedPreferences] для настроек и состояния сессии.
class PrefsStorage {
  PrefsStorage(this._prefs);

  static const String seenOnboardingKey = 'seen_onboarding';
  static const String nicknameKey = 'nickname';
  static const String isDarkModeKey = 'is_dark_mode';
  static const String avatarPathKey = 'avatar_path';

  final SharedPreferences _prefs;

  static Future<PrefsStorage> create() async =>
      PrefsStorage(await SharedPreferences.getInstance());

  bool getBool(String key, {bool defaultValue = false}) =>
      _prefs.getBool(key) ?? defaultValue;

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> remove(String key) => _prefs.remove(key);

  bool get seenOnboarding => getBool(seenOnboardingKey);

  String? get nickname => getString(nicknameKey);

  bool get isDarkMode => getBool(isDarkModeKey);

  String? get avatarPath => getString(avatarPathKey);
}
