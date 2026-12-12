import 'package:campus_game_club/app.dart';
import 'package:campus_game_club/core/storage/file_cache.dart';
import 'package:campus_game_club/core/storage/prefs_storage.dart';
import 'package:campus_game_club/features/games/data/fake_games_repository.dart';
import 'package:campus_game_club/features/games/state/games_notifier.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_notifier.dart';
import 'package:campus_game_club/features/profile/data/auth_repository.dart';
import 'package:campus_game_club/features/profile/state/auth_notifier.dart';
import 'package:campus_game_club/features/profile/state/settings_notifier.dart';
import 'package:campus_game_club/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

class _NoopFileCache extends FileCache {
  @override
  Future<void> saveGames(List<JsonMap> items) async {}

  @override
  Future<CachedPayload?> readGames() async => null;
}

void main() {
  testWidgets(
    'Onboarding -> Login -> каталог игр и лобби, связанные с играми',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PrefsStorage.create();
      final gamesRepository = FakeGamesRepository(delay: Duration.zero);
      final auth = AuthNotifier(
        repository: FakeAuthRepository(),
        secureStorage: MemorySecureStorage(),
        prefs: prefs,
      );
      await auth.restore();

      await tester.pumpWidget(
        CampusGameClubApp(
          prefs: prefs,
          auth: auth,
          settings: SettingsNotifier(prefs: prefs),
          lobbies: LobbiesNotifier(
            repository: FakeLobbiesRepository(
              seed: [buildLobby(gameId: '612')],
            ),
            gameLookup: (id) => lookupGame(gamesRepository, id),
          ),
          games: GamesNotifier(
            repository: gamesRepository,
            cache: _NoopFileCache(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Explore Games'));
      await tester.pumpAndSettle();
      expect(prefs.seenOnboarding, isTrue);

      await tester.enterText(find.byKey(const Key('login-nickname')), 'aidana');
      await tester.enterText(find.byKey(const Key('login-password')), 'secret');
      await tester.tap(find.text('Войти'));
      await tester.pumpAndSettle();

      expect(find.text('Games Catalog'), findsOneWidget);
      expect(find.text('The Witcher 3: Wild Hunt'), findsOneWidget);

      await tester.tap(find.text('Лобби'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(Card),
          matching: find.text('The Witcher 3: Wild Hunt'),
        ),
        findsOneWidget,
      );
    },
  );
}
