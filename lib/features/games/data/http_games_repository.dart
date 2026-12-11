import '../../../core/config/app_env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/game.dart';
import '../models/game_detail.dart';
import 'games_repository.dart';

class HttpGamesRepository implements GamesRepository {
  HttpGamesRepository({required this._apiClient, String? baseUrl})
    : _baseUrl = baseUrl ?? AppEnv.cheapSharkBaseUrl;

  final ApiClient _apiClient;
  final String _baseUrl;

  @override
  Future<List<Game>> fetchGames({
    String query = '',
    int page = 0,
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'storeID': '1',
      'pageNumber': page.toString(),
      'pageSize': pageSize.toString(),
    };

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      params['title'] = trimmed;
    }

    final uri = Uri.parse('$_baseUrl/deals').replace(queryParameters: params);
    final decoded = await _apiClient.getJson(uri);

    if (decoded is! List) {
      throw const BadResponseException(
        'deals',
        'Ожидался список предложений от сервера',
      );
    }

    final games = <Game>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        games.add(Game.fromJson(item));
      }
    }
    return games;
  }

  @override
  Future<GameDetail> fetchGameDetail(String gameId) async {
    final trimmedId = gameId.trim();
    if (trimmedId.isEmpty) {
      throw const NotFoundException('Не указан идентификатор игры');
    }

    final uri = Uri.parse(
      '$_baseUrl/games',
    ).replace(queryParameters: <String, String>{'id': trimmedId});
    final decoded = await _apiClient.getJson(uri);

    if (decoded is! Map<String, dynamic> || decoded.isEmpty) {
      throw const NotFoundException('Игра не найдена');
    }

    return GameDetail.fromJson(decoded, gameId: trimmedId);
  }
}
