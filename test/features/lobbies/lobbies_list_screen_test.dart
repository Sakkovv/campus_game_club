import 'package:campus_game_club/core/network/api_exception.dart';
import 'package:campus_game_club/core/storage/prefs_storage.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_notifier.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_scope.dart';
import 'package:campus_game_club/features/lobbies/ui/lobbies_list_screen.dart';
import 'package:campus_game_club/features/profile/state/profile_scope.dart';
import 'package:campus_game_club/features/profile/state/settings_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

Future<Widget> _host(LobbiesNotifier notifier) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await PrefsStorage.create();
  return SettingsScope(
    notifier: SettingsNotifier(prefs: prefs),
    child: LobbiesScope(
      notifier: notifier,
      child: const MaterialApp(home: LobbiesListScreen()),
    ),
  );
}

void main() {
  testWidgets('503: показывает код ошибки, Retry загружает данные', (
    tester,
  ) async {
    final repo = FlakyLobbiesRepository(
      FakeLobbiesRepository(
        seed: [buildLobby(id: '1', gameId: '612')],
      ),
    );
    await tester.pumpWidget(await _host(LobbiesNotifier(repository: repo)));
    await tester.pumpAndSettle();

    expect(find.text('Ошибка сервера 503'), findsOneWidget);
    expect(find.text('Повторить попытку'), findsOneWidget);

    await tester.tap(find.text('Повторить попытку'));
    await tester.pumpAndSettle();

    expect(repo.fetchCalls, 2);
    expect(find.text('Game #612'), findsOneWidget);
    expect(find.text('Ошибка сервера 503'), findsNothing);
  });

  testWidgets('нет сети: офлайн-заглушка с Retry', (tester) async {
    final repo = FlakyLobbiesRepository(
      FakeLobbiesRepository(),
      error: const NoConnectionException(),
    );
    await tester.pumpWidget(await _host(LobbiesNotifier(repository: repo)));
    await tester.pumpAndSettle();

    expect(find.text('Нет подключения к сети'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
  });

  testWidgets('ширина >= 600 px: две колонки, фильтр по формату', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(
        seed: [
          buildLobby(id: '1', gameId: '10', format: 'Casual'),
          buildLobby(id: '2', gameId: '20', format: 'Ranked'),
        ],
      ),
    );
    await tester.pumpWidget(await _host(notifier));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('lobbies-columns-2')), findsOneWidget);
    expect(find.text('Game #10'), findsOneWidget);
    expect(find.text('Game #20'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Ranked'));
    await tester.pumpAndSettle();

    expect(find.text('Game #10'), findsNothing);
    expect(find.text('Game #20'), findsOneWidget);
  });
}
