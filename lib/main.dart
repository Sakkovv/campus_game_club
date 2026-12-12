import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_env.dart';
import 'core/network/api_client.dart';
import 'core/storage/file_cache.dart';
import 'core/storage/prefs_storage.dart';
import 'core/storage/secure_storage.dart';
import 'features/games/data/fake_games_repository.dart';
import 'features/games/data/games_repository.dart';
import 'features/games/data/http_games_repository.dart';
import 'features/games/models/game.dart';
import 'features/games/state/games_notifier.dart';
import 'features/lobbies/data/lobbies_repository.dart';
import 'features/lobbies/state/lobbies_notifier.dart';
import 'features/profile/data/auth_repository.dart';
import 'features/profile/data/avatar_service.dart';
import 'features/profile/state/auth_notifier.dart';
import 'features/profile/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await PrefsStorage.create();
  final secureStorage = SecureStorage();

  const fakeLatency = Duration(milliseconds: 400);
  final GamesRepository gamesRepository = AppEnv.useFakes
      ? FakeGamesRepository()
      : HttpGamesRepository(apiClient: ApiClient());
  final LobbiesRepository lobbiesRepository = AppEnv.useFakes
      ? FakeLobbiesRepository(latency: fakeLatency)
      : HttpLobbiesRepository(baseUrl: AppEnv.mockApiBaseUrl);
  final AuthRepository authRepository = AppEnv.useFakes
      ? FakeAuthRepository(latency: fakeLatency)
      : HttpAuthRepository(baseUrl: AppEnv.mockApiBaseUrl);

  final auth = AuthNotifier(
    repository: authRepository,
    secureStorage: secureStorage,
    prefs: prefs,
  );
  await auth.restore();

  final settings = SettingsNotifier(
    prefs: prefs,
    avatarPicker: AvatarService().pickAndStore,
  );

  final games = GamesNotifier(repository: gamesRepository, cache: FileCache());

  final lobbies = LobbiesNotifier(
    repository: lobbiesRepository,
    gameLookup: (gameId) => lookupGame(gamesRepository, gameId),
    onUnauthorized: auth.handleUnauthorized,
  );

  runApp(
    CampusGameClubApp(
      prefs: prefs,
      auth: auth,
      settings: settings,
      lobbies: lobbies,
      games: games,
    ),
  );
}

/// Связывание лобби с каталогом: название и обложка игры по её ID.
Future<Game?> lookupGame(GamesRepository repository, String gameId) async {
  final detail = await repository.fetchGameDetail(gameId);
  return Game(
    gameId: detail.gameId,
    title: detail.title,
    salePrice: detail.cheapestPriceEver,
    normalPrice: detail.cheapestPriceEver,
    metacriticScore: 0,
    steamRatingText: null,
    thumb: detail.thumb,
  );
}
