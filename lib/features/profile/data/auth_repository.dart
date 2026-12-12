import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';

abstract interface class AuthRepository {
  /// Возвращает токен сессии.
  Future<String> login({required String nickname, required String password});
  Future<void> logout();
}

/// Офлайн-реализация: принимает любой ник и пароль от 4 символов.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.latency = Duration.zero});

  final Duration latency;

  @override
  Future<String> login({
    required String nickname,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (password.length < 4) {
      throw const UnauthorizedException('Неверный логин или пароль');
    }
    return 'fake-token-$nickname';
  }

  @override
  Future<void> logout() async {}
}

/// REST-реализация: POST /sessions на MockAPI.io.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  @override
  Future<String> login({
    required String nickname,
    required String password,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$baseUrl/sessions'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'nickname': nickname, 'password': password}),
          )
          .timeout(timeout);
    } on SocketException catch (error) {
      developer.log('No connection', name: 'NETWORK', error: error);
      throw const NoConnectionException();
    } on TimeoutException catch (error) {
      developer.log('Login timeout', name: 'NETWORK', error: error);
      throw const NoConnectionException();
    } on http.ClientException catch (error) {
      developer.log('Client exception', name: 'NETWORK', error: error);
      throw const NoConnectionException();
    }

    final code = response.statusCode;
    if (code == 401 || code == 403) {
      throw const UnauthorizedException('Неверный логин или пароль');
    }
    if (code == 404) throw const NotFoundException();
    if (code >= 500 || code < 200 || code >= 300) throw ServerException(code);

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException catch (error) {
      developer.log('Invalid JSON', name: 'NETWORK', error: error);
      throw const BadResponseException('body');
    }
    final token = decoded is Map<String, dynamic> ? decoded['token'] : null;
    if (token is! String || token.isEmpty) {
      developer.log('Session response without token', name: 'NETWORK');
      throw const BadResponseException('token');
    }
    return token;
  }

  /// MockAPI не хранит серверные сессии: выход — локальная очистка токена.
  @override
  Future<void> logout() async {}
}
