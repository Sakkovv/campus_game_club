import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/network/api_exception.dart';
import '../models/lobby.dart';

abstract interface class LobbiesRepository {
  Future<List<Lobby>> fetchLobbies();
  Future<Lobby> createLobby(Lobby lobby);
  Future<Lobby> updateLobby(Lobby lobby);
  Future<void> deleteLobby(String id);
}

/// In-memory реализация для режима USE_FAKES=true и тестов.
class FakeLobbiesRepository implements LobbiesRepository {
  FakeLobbiesRepository({List<Lobby>? seed, this.latency = Duration.zero})
    : _lobbies = [...seed ?? _defaultSeed()];

  final Duration latency;
  final List<Lobby> _lobbies;
  int _nextId = 100;

  static List<Lobby> _defaultSeed() {
    final now = DateTime.now();
    return [
      Lobby(
        id: '1',
        gameId: '612',
        hostNickname: 'aidana',
        format: 'Casual',
        startTime: now.add(const Duration(hours: 2)),
        playersNeeded: 3,
        lobbyCode: 'KBTU-101',
        note: 'Собираемся в коворкинге на 3 этаже',
      ),
      Lobby(
        id: '2',
        gameId: '167613',
        hostNickname: 'timur',
        format: 'Ranked',
        startTime: now.add(const Duration(days: 1)),
        playersNeeded: 4,
        lobbyCode: 'KBTU-202',
      ),
      Lobby(
        id: '3',
        gameId: '219',
        hostNickname: 'dana',
        format: 'Tournament',
        startTime: now.add(const Duration(days: 3)),
        playersNeeded: 8,
        lobbyCode: 'KBTU-303',
        note: 'Турнир факультета, нужна регистрация',
      ),
    ];
  }

  Future<void> _delay() => Future<void>.delayed(latency);

  @override
  Future<List<Lobby>> fetchLobbies() async {
    await _delay();
    return List.unmodifiable(_lobbies);
  }

  @override
  Future<Lobby> createLobby(Lobby lobby) async {
    await _delay();
    final created = lobby.copyWith(id: '${_nextId++}');
    _lobbies.add(created);
    return created;
  }

  @override
  Future<Lobby> updateLobby(Lobby lobby) async {
    await _delay();
    final index = _lobbies.indexWhere((l) => l.id == lobby.id);
    if (index == -1) {
      throw const NotFoundException();
    }
    _lobbies[index] = lobby;
    return lobby;
  }

  @override
  Future<void> deleteLobby(String id) async {
    await _delay();
    final before = _lobbies.length;
    _lobbies.removeWhere((l) => l.id == id);
    if (_lobbies.length == before) {
      throw const NotFoundException();
    }
  }
}

/// REST-реализация поверх MockAPI.io (`/lobbies`).
class HttpLobbiesRepository implements LobbiesRepository {
  HttpLobbiesRepository({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  @override
  Future<List<Lobby>> fetchLobbies() async {
    final body = await _send(() => _client.get(_uri('/lobbies')));
    if (body is! List) {
      throw _badResponse('lobbies');
    }
    return body.whereType<Map<String, dynamic>>().map(Lobby.fromJson).toList();
  }

  @override
  Future<Lobby> createLobby(Lobby lobby) async {
    final payload = lobby.toJson()..remove('id');
    final body = await _send(
      () => _client.post(
        _uri('/lobbies'),
        headers: _headers,
        body: jsonEncode(payload),
      ),
    );
    return _parseLobby(body);
  }

  @override
  Future<Lobby> updateLobby(Lobby lobby) async {
    final body = await _send(
      () => _client.put(
        _uri('/lobbies/${lobby.id}'),
        headers: _headers,
        body: jsonEncode(lobby.toJson()),
      ),
    );
    return _parseLobby(body);
  }

  @override
  Future<void> deleteLobby(String id) async {
    await _send(() => _client.delete(_uri('/lobbies/$id')));
  }

  Lobby _parseLobby(Object? body) {
    if (body is! Map<String, dynamic>) {
      throw _badResponse('lobby');
    }
    return Lobby.fromJson(body);
  }

  BadResponseException _badResponse(String field) {
    developer.log('Unexpected response shape: $field', name: 'NETWORK');
    return BadResponseException(field);
  }

  Future<Object?> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on SocketException catch (error) {
      developer.log('No connection', name: 'NETWORK', error: error);
      throw const NoConnectionException();
    } on TimeoutException catch (error) {
      developer.log('Request timeout', name: 'NETWORK', error: error);
      throw const NoConnectionException();
    } on http.ClientException catch (error) {
      developer.log('Client exception', name: 'NETWORK', error: error);
      throw const NoConnectionException();
    }

    final code = response.statusCode;
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    if (code < 200 || code >= 300) {
      throw ServerException(code, 'Неожиданный ответ сервера');
    }
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      developer.log('Invalid JSON', name: 'NETWORK', error: error);
      throw const BadResponseException('body');
    }
  }
}
