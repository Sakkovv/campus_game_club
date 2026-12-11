import 'package:flutter/material.dart';

import 'core/config/app_env.dart';
import 'core/network/api_client.dart';
import 'core/storage/file_cache.dart';
import 'features/games/data/fake_games_repository.dart';
import 'features/games/data/games_repository.dart';
import 'features/games/data/http_games_repository.dart';
import 'features/games/state/games_notifier.dart';
import 'features/games/ui/games_catalog_screen.dart';
import 'features/games/ui/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusGameClubApp());
}

class CampusGameClubApp extends StatefulWidget {
  const CampusGameClubApp({
    this.repositoryOverride,
    this.cacheOverride,
    super.key,
  });

  final GamesRepository? repositoryOverride;
  final FileCache? cacheOverride;

  @override
  State<CampusGameClubApp> createState() => _CampusGameClubAppState();
}

class _CampusGameClubAppState extends State<CampusGameClubApp> {
  late final GamesNotifier _gamesNotifier;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    final repository =
        widget.repositoryOverride ??
        (AppEnv.useFakes
            ? FakeGamesRepository()
            : HttpGamesRepository(apiClient: ApiClient()));
    final cache = widget.cacheOverride ?? FileCache();

    _gamesNotifier = GamesNotifier(repository: repository, cache: cache);
  }

  @override
  void dispose() {
    _gamesNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Game Club',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: _showOnboarding
          ? OnboardingScreen(
              onGetStarted: () {
                setState(() {
                  _showOnboarding = false;
                });
              },
            )
          : GamesCatalogScreen(notifier: _gamesNotifier),
    );
  }
}
