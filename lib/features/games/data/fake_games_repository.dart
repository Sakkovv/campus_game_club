import '../../../core/network/api_exception.dart';
import '../models/game.dart';
import '../models/game_detail.dart';
import 'games_repository.dart';

class FakeGamesRepository implements GamesRepository {
  FakeGamesRepository({this.delay = const Duration(milliseconds: 250)});

  final Duration delay;

  static const List<Game> _catalog = <Game>[
    Game(
      gameId: '612',
      title: 'The Witcher 3: Wild Hunt',
      salePrice: '7.99',
      normalPrice: '39.99',
      metacriticScore: 93,
      steamRatingText: 'Overwhelmingly Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/292030/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '146',
      title: 'Counter-Strike 2',
      salePrice: '0.00',
      normalPrice: '0.00',
      metacriticScore: 83,
      steamRatingText: 'Very Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/730/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '218',
      title: 'Dota 2',
      salePrice: '0.00',
      normalPrice: '0.00',
      metacriticScore: 90,
      steamRatingText: 'Very Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/570/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '234561',
      title: 'Elden Ring',
      salePrice: '35.99',
      normalPrice: '59.99',
      metacriticScore: 94,
      steamRatingText: 'Very Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1245620/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '220194',
      title: 'Cyberpunk 2077',
      salePrice: '23.99',
      normalPrice: '59.99',
      metacriticScore: 86,
      steamRatingText: 'Very Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1091500/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '248912',
      title: "Baldur's Gate 3",
      salePrice: '47.99',
      normalPrice: '59.99',
      metacriticScore: 96,
      steamRatingText: 'Overwhelmingly Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1086940/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '188241',
      title: 'Red Dead Redemption 2',
      salePrice: '19.79',
      normalPrice: '59.99',
      metacriticScore: 93,
      steamRatingText: 'Very Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1174180/capsule_sm_120.jpg',
    ),
    Game(
      gameId: '205411',
      title: 'Hades',
      salePrice: '9.99',
      normalPrice: '24.99',
      metacriticScore: 93,
      steamRatingText: 'Overwhelmingly Positive',
      thumb:
          'https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1145360/capsule_sm_120.jpg',
    ),
  ];

  @override
  Future<List<Game>> fetchGames({
    String query = '',
    int page = 0,
    int pageSize = 20,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final normalized = query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? _catalog
        : _catalog
              .where((game) => game.title.toLowerCase().contains(normalized))
              .toList(growable: false);

    final start = page * pageSize;
    if (start >= filtered.length) {
      return const <Game>[];
    }

    final end = (start + pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  @override
  Future<GameDetail> fetchGameDetail(String gameId) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final match = _catalog.where((g) => g.gameId == gameId).firstOrNull;
    if (match == null) {
      throw const NotFoundException('Игра не найдена');
    }

    return GameDetail(
      gameId: match.gameId,
      title: match.title,
      thumb: match.thumb,
      cheapestPriceEver: match.salePrice,
      dealsCount: 4,
    );
  }
}
