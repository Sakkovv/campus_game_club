import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_env.dart';
import 'core/storage/prefs_storage.dart';
import 'core/storage/secure_storage.dart';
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

  // TODO(Участник А): передать gameLookup из GamesRepository для LobbyWithGame,
  // gamesTab: GamesCatalogScreen и onboardingBuilder: OnboardingScreen.
  final lobbies = LobbiesNotifier(
    repository: lobbiesRepository,
    onUnauthorized: auth.handleUnauthorized,
  );

  runApp(
    CampusGameClubApp(
      prefs: prefs,
      auth: auth,
      settings: settings,
      lobbies: lobbies,
    ),
  );
}
