import '../models/game.dart';
import '../models/game_detail.dart';

abstract interface class GamesRepository {
  Future<List<Game>> fetchGames({
    String query = '',
    int page = 0,
    int pageSize = 20,
  });

  Future<GameDetail> fetchGameDetail(String gameId);
}
