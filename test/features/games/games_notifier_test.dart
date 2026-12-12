import 'package:campus_game_club/core/network/api_exception.dart';
import 'package:campus_game_club/core/storage/file_cache.dart';
import 'package:campus_game_club/features/games/data/games_repository.dart';
import 'package:campus_game_club/features/games/models/game.dart';
import 'package:campus_game_club/features/games/models/game_detail.dart';
import 'package:campus_game_club/features/games/state/games_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubGamesRepository implements GamesRepository {
  List<Game> nextGames = const <Game>[];
  ApiException? errorToThrow;
  final List<({String query, int page, int pageSize})> calls =
      <({String query, int page, int pageSize})>[];

  @override
  Future<List<Game>> fetchGames({
    String query = '',
    int page = 0,
    int pageSize = 20,
  }) async {
    calls.add((query: query, page: page, pageSize: pageSize));
    final error = errorToThrow;
    if (error != null) {
      throw error;
    }
    return nextGames;
  }

  @override
  Future<GameDetail> fetchGameDetail(String gameId) async {
    final error = errorToThrow;
    if (error != null) {
      throw error;
    }
    return GameDetail(
      gameId: gameId,
      title: 'Test Game',
      thumb: '',
      cheapestPriceEver: '9.99',
      dealsCount: 2,
    );
  }
}

typedef JsonMap = Map<String, dynamic>;

class _MemoryFileCache extends FileCache {
  CachedPayload? payload;

  @override
  Future<void> saveGames(List<JsonMap> items) async {
    payload = CachedPayload(
      items: items,
      cachedAt: DateTime(2026, 12, 12, 12, 0),
    );
  }

  @override
  Future<CachedPayload?> readGames() async => payload;
}

Game _sampleGame(String id, String title) {
  return Game(
    gameId: id,
    title: title,
    salePrice: '9.99',
    normalPrice: '19.99',
    metacriticScore: 88,
    steamRatingText: 'Very Positive',
    thumb: '',
  );
}

void main() {
  test('loadInitial fetches games and writes them to cache', () async {
    final repo = _StubGamesRepository()
      ..nextGames = <Game>[
        _sampleGame('1', 'Hades'),
        _sampleGame('2', 'Celeste'),
      ];
    final cache = _MemoryFileCache();
    final notifier = GamesNotifier(repository: repo, cache: cache, pageSize: 2);

    await notifier.loadInitial();

    expect(notifier.isLoading, isFalse);
    expect(notifier.errorMessage, isNull);
    expect(notifier.isOfflineCache, isFalse);
    expect(notifier.games, hasLength(2));
    expect(notifier.hasMore, isTrue);
    expect(cache.payload?.items, hasLength(2));

    notifier.dispose();
  });

  test(
    'loadMore appends next page and stops when fewer items arrive',
    () async {
      final repo = _StubGamesRepository()
        ..nextGames = <Game>[
          _sampleGame('1', 'Hades'),
          _sampleGame('2', 'Celeste'),
        ];
      final notifier = GamesNotifier(repository: repo, pageSize: 2);

      await notifier.loadInitial();
      repo.nextGames = <Game>[_sampleGame('3', 'Hollow Knight')];
      await notifier.loadMore();

      expect(notifier.games.map((g) => g.title), <String>[
        'Hades',
        'Celeste',
        'Hollow Knight',
      ]);
      expect(notifier.hasMore, isFalse);

      notifier.dispose();
    },
  );

  test('restores cached games when NoConnectionException occurs', () async {
    final repo = _StubGamesRepository()
      ..nextGames = <Game>[_sampleGame('1', 'The Witcher 3')];
    final cache = _MemoryFileCache();
    final notifier = GamesNotifier(repository: repo, cache: cache);

    await notifier.loadInitial();

    repo.errorToThrow = const NoConnectionException('No internet');
    await notifier.loadInitial();

    expect(notifier.errorMessage, isNull);
    expect(notifier.isOfflineCache, isTrue);
    expect(notifier.cachedAt, isNotNull);
    expect(notifier.games.single.title, 'The Witcher 3');

    notifier.dispose();
  });

  test('exposes errorMessage when offline and cache is empty', () async {
    final repo = _StubGamesRepository()
      ..errorToThrow = const NoConnectionException('No internet');
    final notifier = GamesNotifier(repository: repo, cache: _MemoryFileCache());

    await notifier.loadInitial();

    expect(notifier.games, isEmpty);
    expect(notifier.isOfflineCache, isFalse);
    expect(notifier.errorMessage, 'No internet');

    notifier.dispose();
  });

  test('onSearchChanged debounces rapid input into one request', () async {
    final repo = _StubGamesRepository()
      ..nextGames = <Game>[_sampleGame('1', 'Elden Ring')];
    final notifier = GamesNotifier(
      repository: repo,
      debounceDuration: const Duration(milliseconds: 50),
    );

    notifier.onSearchChanged('E');
    notifier.onSearchChanged('El');
    notifier.onSearchChanged('Elden');

    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(repo.calls, hasLength(1));
    expect(repo.calls.single.query, 'Elden');

    notifier.dispose();
  });
}
