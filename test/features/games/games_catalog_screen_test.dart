import 'package:campus_game_club/core/network/api_exception.dart';
import 'package:campus_game_club/features/games/data/fake_games_repository.dart';
import 'package:campus_game_club/features/games/data/games_repository.dart';
import 'package:campus_game_club/features/games/models/game.dart';
import 'package:campus_game_club/features/games/models/game_detail.dart';
import 'package:campus_game_club/features/games/state/games_notifier.dart';
import 'package:campus_game_club/features/games/ui/games_catalog_screen.dart';
import 'package:campus_game_club/features/games/ui/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingThenRecoveringRepository implements GamesRepository {
  bool shouldFail = true;

  @override
  Future<List<Game>> fetchGames({
    String query = '',
    int page = 0,
    int pageSize = 20,
  }) async {
    if (shouldFail) {
      throw const ServerException(503, 'Service unavailable');
    }
    return const <Game>[
      Game(
        gameId: '612',
        title: 'The Witcher 3: Wild Hunt',
        salePrice: '7.99',
        normalPrice: '39.99',
        metacriticScore: 93,
        steamRatingText: 'Overwhelmingly Positive',
        thumb: '',
      ),
    ];
  }

  @override
  Future<GameDetail> fetchGameDetail(String gameId) async {
    return const GameDetail(
      gameId: '612',
      title: 'The Witcher 3: Wild Hunt',
      thumb: '',
      cheapestPriceEver: '7.99',
      dealsCount: 4,
    );
  }
}

void main() {
  testWidgets('OnboardingScreen triggers onGetStarted tap', (tester) async {
    var started = false;

    await tester.pumpWidget(
      MaterialApp(home: OnboardingScreen(onGetStarted: () => started = true)),
    );

    expect(find.text('Campus Game Club'), findsOneWidget);
    await tester.tap(find.text('Explore Games'));
    expect(started, isTrue);
  });

  testWidgets('GamesCatalogScreen renders list from FakeGamesRepository', (
    tester,
  ) async {
    final notifier = GamesNotifier(
      repository: FakeGamesRepository(delay: Duration.zero),
    );
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      MaterialApp(home: GamesCatalogScreen(notifier: notifier)),
    );
    await tester.pumpAndSettle();

    expect(find.text('The Witcher 3: Wild Hunt'), findsOneWidget);
    expect(find.text('\$7.99'), findsOneWidget);
    expect(find.text('MC 93'), findsOneWidget);
  });

  testWidgets('GamesCatalogScreen shows error and retries successfully', (
    tester,
  ) async {
    final repo = _FailingThenRecoveringRepository();
    final notifier = GamesNotifier(repository: repo);
    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      MaterialApp(home: GamesCatalogScreen(notifier: notifier)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('The Witcher 3: Wild Hunt'), findsOneWidget);
  });
}
