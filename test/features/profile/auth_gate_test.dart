import 'package:campus_game_club/app.dart';
import 'package:campus_game_club/core/storage/prefs_storage.dart';
import 'package:campus_game_club/features/games/data/fake_games_repository.dart';
import 'package:campus_game_club/features/games/state/games_notifier.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_notifier.dart';
import 'package:campus_game_club/features/profile/data/auth_repository.dart';
import 'package:campus_game_club/features/profile/state/auth_notifier.dart';
import 'package:campus_game_club/features/profile/state/settings_notifier.dart';
import 'package:campus_game_club/features/profile/ui/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

class _TestApp {
  _TestApp(this.storage, this.prefs)
    : auth = AuthNotifier(
        repository: FakeAuthRepository(),
        secureStorage: storage,
        prefs: prefs,
      );

  final MemorySecureStorage storage;
  final PrefsStorage prefs;
  final AuthNotifier auth;

  static Future<_TestApp> create({String? token}) async {
    SharedPreferences.setMockInitialValues({'seen_onboarding': true});
    final prefs = await PrefsStorage.create();
    final app = _TestApp(MemorySecureStorage(token), prefs);
    await app.auth.restore();
    return app;
  }

  Widget build() => CampusGameClubApp(
    prefs: prefs,
    auth: auth,
    settings: SettingsNotifier(prefs: prefs),
    lobbies: LobbiesNotifier(repository: FakeLobbiesRepository(seed: [])),
    games: GamesNotifier(repository: FakeGamesRepository(delay: Duration.zero)),
  );
}

void main() {
  testWidgets('AuthGate: Login -> Home после входа и обратно после выхода', (
    tester,
  ) async {
    final app = await _TestApp.create();
    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Войти'));
    await tester.pump();
    expect(find.text('Введите никнейм'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-nickname')), 'aidana');
    await tester.enterText(find.byKey(const Key('login-password')), 'secret');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(app.storage.token, 'fake-token-aidana');
    expect(app.prefs.nickname, 'aidana');

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Выйти'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Выйти'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(app.storage.token, isNull);
  });

  testWidgets('AuthGate: сохранённый токен сразу открывает Home, 401 — Login', (
    tester,
  ) async {
    final app = await _TestApp.create(token: 'saved-token');
    await tester.pumpWidget(app.build());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    await app.auth.handleUnauthorized();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Сессия истекла'), findsOneWidget);
    expect(app.storage.token, isNull);
  });
}
