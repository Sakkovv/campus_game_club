import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/state/load_status.dart';
import '../../games/models/game.dart';
import '../data/lobbies_repository.dart';
import '../models/lobby.dart';
import '../models/lobby_with_game.dart';

/// Поиск игры по id для связывания лобби с каталогом (даёт модуль games).
typedef GameLookup = Future<Game?> Function(String gameId);

/// Вид ошибки, понятный UI без импорта core/network.
enum LobbiesErrorKind { none, offline, server, notFound, unauthorized, other }

class LobbiesNotifier extends ChangeNotifier {
  LobbiesNotifier({
    required this._repository,
    this._gameLookup,
    this.onUnauthorized,
  });

  final LobbiesRepository _repository;
  final GameLookup? _gameLookup;
  final VoidCallback? onUnauthorized;

  LoadStatus _status = LoadStatus.initial;
  List<LobbyWithGame> _items = const [];
  String? _formatFilter;
  bool _isMutating = false;
  LobbiesErrorKind _errorKind = LobbiesErrorKind.none;
  String? _errorMessage;
  int? _errorCode;
  final Map<String, Future<Game?>> _gameCache = {};

  LoadStatus get status => _status;
  bool get isMutating => _isMutating;
  LobbiesErrorKind get errorKind => _errorKind;
  String? get errorMessage => _errorMessage;
  int? get errorCode => _errorCode;
  String? get formatFilter => _formatFilter;
  List<LobbyWithGame> get allItems => _items;

  List<LobbyWithGame> get items {
    final filter = _formatFilter;
    if (filter == null) return _items;
    return _items.where((i) => i.lobby.format == filter).toList();
  }

  LobbyWithGame? findById(String id) {
    for (final item in _items) {
      if (item.lobby.id == id) return item;
    }
    return null;
  }

  void setFormatFilter(String? format) {
    _formatFilter = format;
    notifyListeners();
  }

  Future<void> load() async {
    _status = LoadStatus.loading;
    _clearError();
    notifyListeners();
    try {
      final lobbies = [...await _repository.fetchLobbies()];
      lobbies.sort((a, b) => a.startTime.compareTo(b.startTime));
      _items = await Future.wait(lobbies.map(_attachGame));
      _status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on ApiException catch (error) {
      _setError(error);
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Возвращает true при успехе; при ошибке — false и заполненный [errorMessage].
  Future<bool> createLobby(Lobby lobby) => _mutate(() async {
    final created = await _repository.createLobby(lobby);
    _items = [..._items, await _attachGame(created)];
  });

  Future<bool> updateLobby(Lobby lobby) => _mutate(() async {
    final updated = await _repository.updateLobby(lobby);
    final withGame = await _attachGame(updated);
    _items = [
      for (final item in _items) item.lobby.id == updated.id ? withGame : item,
    ];
  });

  Future<bool> deleteLobby(String id) => _mutate(() async {
    await _repository.deleteLobby(id);
    _items = _items.where((i) => i.lobby.id != id).toList();
  });

  Future<bool> _mutate(Future<void> Function() action) async {
    _isMutating = true;
    _clearError();
    notifyListeners();
    var ok = true;
    try {
      await action();
      if (_status != LoadStatus.error) {
        _status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
      }
    } on ApiException catch (error) {
      _setError(error);
      ok = false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
    return ok;
  }

  Future<LobbyWithGame> _attachGame(Lobby lobby) async {
    final lookup = _gameLookup;
    if (lookup == null) return LobbyWithGame(lobby: lobby);
    // Кэшируем Future, чтобы параллельные лобби одной игры делали один запрос.
    final pending = _gameCache.putIfAbsent(
      lobby.gameId,
      () => lookup(lobby.gameId),
    );
    try {
      return LobbyWithGame(lobby: lobby, game: await pending);
    } on Exception catch (error) {
      _gameCache.remove(lobby.gameId);
      developer.log(
        'Game lookup failed for ${lobby.gameId}',
        name: 'LOBBIES',
        error: error,
      );
      return LobbyWithGame(lobby: lobby);
    }
  }

  void _clearError() {
    _errorKind = LobbiesErrorKind.none;
    _errorMessage = null;
    _errorCode = null;
  }

  void _setError(ApiException error) {
    developer.log('Lobbies error', name: 'LOBBIES', error: error);
    _errorMessage = error.message;
    switch (error) {
      case NoConnectionException():
        _errorKind = LobbiesErrorKind.offline;
      case ServerException(:final statusCode):
        _errorKind = LobbiesErrorKind.server;
        _errorCode = statusCode;
      case NotFoundException():
        _errorKind = LobbiesErrorKind.notFound;
      case UnauthorizedException():
        _errorKind = LobbiesErrorKind.unauthorized;
        onUnauthorized?.call();
      case BadResponseException():
        _errorKind = LobbiesErrorKind.other;
    }
  }
}
