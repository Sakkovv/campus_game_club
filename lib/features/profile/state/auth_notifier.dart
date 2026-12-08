import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/state/load_status.dart';
import '../../../core/storage/prefs_storage.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/auth_repository.dart';

/// Управляет статусом авторизации: токен в SecureStorage, ник в Prefs.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier({
    required this._repository,
    required this._secureStorage,
    required this._prefs,
  });

  final AuthRepository _repository;
  final SecureStorage _secureStorage;
  final PrefsStorage _prefs;

  LoadStatus _status = LoadStatus.initial;
  bool _isAuthenticated = false;
  bool _isRestored = false;
  String? _errorMessage;

  LoadStatus get status => _status;
  bool get isLoading => _status == LoadStatus.loading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isRestored => _isRestored;
  String? get errorMessage => _errorMessage;

  /// Восстанавливает сессию по сохранённому токену при старте.
  Future<void> restore() async {
    try {
      final token = await _secureStorage.readToken();
      _isAuthenticated = token != null && token.isNotEmpty;
    } on Exception catch (error, stackTrace) {
      developer.log(
        'Failed to read token',
        name: 'AUTH',
        error: error,
        stackTrace: stackTrace,
      );
      _isAuthenticated = false;
    }
    _isRestored = true;
    notifyListeners();
  }

  Future<bool> login({
    required String nickname,
    required String password,
  }) async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      final token = await _repository.login(
        nickname: nickname.trim(),
        password: password,
      );
      await _secureStorage.saveToken(token);
      await _prefs.setString(PrefsStorage.nicknameKey, nickname.trim());
      _isAuthenticated = true;
      _status = LoadStatus.data;
    } on ApiException catch (error) {
      developer.log('Login failed', name: 'AUTH', error: error);
      _errorMessage = error is ServerException
          ? '${error.message} (${error.statusCode})'
          : error.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
    return _isAuthenticated;
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } on ApiException catch (error) {
      developer.log('Logout request failed', name: 'AUTH', error: error);
    }
    await _secureStorage.clearToken();
    _isAuthenticated = false;
    _status = LoadStatus.initial;
    notifyListeners();
  }

  /// Глобальная реакция на 401: сброс токена и возврат на LoginScreen.
  Future<void> handleUnauthorized() async {
    await _secureStorage.clearToken();
    _isAuthenticated = false;
    _errorMessage = const UnauthorizedException().message;
    _status = LoadStatus.error;
    notifyListeners();
  }
}
