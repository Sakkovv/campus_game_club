import 'package:campus_game_club/core/storage/prefs_storage.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_notifier.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_scope.dart';
import 'package:campus_game_club/features/lobbies/ui/lobby_form_screen.dart';
import 'package:campus_game_club/features/profile/state/profile_scope.dart';
import 'package:campus_game_club/features/profile/state/settings_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('форма при шрифте 1.5x: предзаполнение, валидация, создание', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'nickname': 'aidana'});
    final prefs = await PrefsStorage.create();
    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(seed: []),
    );

    await tester.pumpWidget(
      SettingsScope(
        notifier: SettingsNotifier(prefs: prefs),
        child: LobbiesScope(
          notifier: notifier,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child ?? const SizedBox.shrink(),
            ),
            home: const LobbyFormScreen(initialGameId: '612'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('612'), findsOneWidget);
    expect(find.text('aidana'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Сколько игроков нужно'),
      '99',
    );
    final submit = find.widgetWithText(FilledButton, 'Создать лобби');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('От 1 до 20 игроков'), findsOneWidget);
    expect(notifier.allItems, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Сколько игроков нужно'),
      '3',
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(notifier.allItems.single.lobby.gameId, '612');
    expect(notifier.allItems.single.lobby.hostNickname, 'aidana');
    expect(tester.takeException(), isNull);
  });
}
