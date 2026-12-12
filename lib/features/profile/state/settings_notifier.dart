import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../core/storage/prefs_storage.dart';

/// Источник нового аватара (галерея); возвращает путь или null при отмене.
typedef AvatarPicker = Future<String?> Function();

/// Настройки профиля: тема, никнейм, аватар.
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier({required PrefsStorage prefs, this._avatarPicker})
    : _prefs = prefs,
      _isDarkMode = prefs.isDarkMode,
      _nickname = prefs.nickname ?? '',
      _avatarPath = prefs.avatarPath;

  final PrefsStorage _prefs;
  final AvatarPicker? _avatarPicker;

  bool _isDarkMode;
  String _nickname;
  String? _avatarPath;
  bool _isPickingAvatar = false;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  String get nickname => _nickname;
  String? get avatarPath => _avatarPath;
  bool get isPickingAvatar => _isPickingAvatar;
  bool get canPickAvatar => _avatarPicker != null;

  /// Перечитывает значения, которые могли измениться (ник после логина).
  void reload() {
    _nickname = _prefs.nickname ?? '';
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    await _prefs.setBool(PrefsStorage.isDarkModeKey, value);
  }

  Future<void> setNickname(String value) async {
    _nickname = value.trim();
    notifyListeners();
    await _prefs.setString(PrefsStorage.nicknameKey, _nickname);
  }

  /// Возвращает false, если выбрать аватар не удалось.
  Future<bool> pickAvatar() async {
    final picker = _avatarPicker;
    if (picker == null) return false;
    _isPickingAvatar = true;
    notifyListeners();
    try {
      final path = await picker();
      if (path != null) {
        _avatarPath = path;
        await _prefs.setString(PrefsStorage.avatarPathKey, path);
      }
      return true;
    } on Exception catch (error, stackTrace) {
      developer.log(
        'Avatar pick failed',
        name: 'PROFILE',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      _isPickingAvatar = false;
      notifyListeners();
    }
  }
}
