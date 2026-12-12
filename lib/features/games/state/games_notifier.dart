import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/file_cache.dart';
import '../data/games_repository.dart';
import '../models/game.dart';
import '../models/game_detail.dart';

class GamesNotifier extends ChangeNotifier {
  GamesNotifier({
    required this._repository,
    this._cache,
    this.pageSize = 20,
    this.debounceDuration = const Duration(milliseconds: 400),
  });

  final GamesRepository _repository;
  final FileCache? _cache;
  final int pageSize;
  final Duration debounceDuration;

  List<Game> _games = const <Game>[];
  List<Game> get games => _games;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isOfflineCache = false;
  bool get isOfflineCache => _isOfflineCache;

  DateTime? _cachedAt;
  DateTime? get cachedAt => _cachedAt;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  String _query = '';
  String get query => _query;

  int _page = 0;
  Timer? _debounceTimer;

  bool get isEmpty => !_isLoading && _errorMessage == null && _games.isEmpty;

  void onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      loadInitial(query: value);
    });
  }

  Future<void> loadInitial({String? query}) async {
    if (query != null) {
      _query = query.trim();
    }

    _page = 0;
    _hasMore = true;
    _errorMessage = null;
    _isOfflineCache = false;
    _cachedAt = null;
    _isLoading = true;
    notifyListeners();

    try {
      final fetched = await _repository.fetchGames(
        query: _query,
        page: 0,
        pageSize: pageSize,
      );
      _games = fetched;
      _hasMore = fetched.length >= pageSize;

      if (_query.isEmpty && fetched.isNotEmpty) {
        await _saveToCache(fetched);
      }
    } on NoConnectionException catch (e) {
      final restored = await _tryRestoreFromCache();
      if (!restored) {
        _games = const <Game>[];
        _errorMessage = e.message;
      }
    } on ApiException catch (e) {
      _games = const <Game>[];
      _errorMessage = e.message;
    } catch (_) {
      _games = const <Game>[];
      _errorMessage = 'Не удалось загрузить каталог игр';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore || _isOfflineCache) {
      return;
    }

    final nextPage = _page + 1;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final fetched = await _repository.fetchGames(
        query: _query,
        page: nextPage,
        pageSize: pageSize,
      );
      _games = <Game>[..._games, ...fetched];
      _page = nextPage;
      _hasMore = fetched.length >= pageSize;
    } on ApiException {
      _hasMore = false;
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<GameDetail> fetchGameDetail(String gameId) {
    return _repository.fetchGameDetail(gameId);
  }

  Future<void> _saveToCache(List<Game> items) async {
    final cache = _cache;
    if (cache == null) return;

    try {
      final raw = items.map((g) => g.toJson()).toList(growable: false);
      await cache.saveGames(raw);
    } catch (_) {}
  }

  Future<bool> _tryRestoreFromCache() async {
    final cache = _cache;
    if (cache == null || _query.isNotEmpty) {
      return false;
    }

    try {
      final payload = await cache.readGames();
      if (payload == null || payload.items.isEmpty) {
        return false;
      }

      final restored = <Game>[];
      for (final item in payload.items) {
        restored.add(Game.fromJson(item));
      }

      if (restored.isEmpty) {
        return false;
      }

      _games = restored;
      _isOfflineCache = true;
      _cachedAt = payload.cachedAt;
      _hasMore = false;
      _errorMessage = null;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
