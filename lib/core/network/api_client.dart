import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 12)})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Map<String, String> _buildHeaders([Map<String, String>? extra]) {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'User-Agent': 'CampusGameClub/1.0 (KBTU Student Project)',
      ...?extra,
    };
  }

  Future<dynamic> getJson(Uri uri, {Map<String, String>? headers}) async {
    return _send(() => _client.get(uri, headers: _buildHeaders(headers)));
  }

  Future<dynamic> postJson(
    Uri uri, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    return _send(
      () => _client.post(
        uri,
        headers: _buildHeaders(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<dynamic> putJson(
    Uri uri, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    return _send(
      () => _client.put(
        uri,
        headers: _buildHeaders(headers),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<void> delete(Uri uri, {Map<String, String>? headers}) async {
    await _send(
      () => _client.delete(uri, headers: _buildHeaders(headers)),
      expectBody: false,
    );
  }

  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    bool expectBody = true,
  }) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const NoConnectionException('Превышено время ожидания сервера');
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }

    final status = response.statusCode;
    if (status == 401) {
      throw const UnauthorizedException();
    }
    if (status == 404) {
      throw const NotFoundException();
    }
    if (status == 429) {
      throw const ServerException(
        429,
        'Слишком много запросов, попробуйте позже',
      );
    }
    if (status >= 400) {
      throw ServerException(status);
    }

    if (!expectBody || response.body.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const BadResponseException('body', 'Сервер вернул невалидный JSON');
    }
  }

  void close() {
    _client.close();
  }
}
