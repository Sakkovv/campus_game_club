import 'package:campus_game_club/core/storage/file_cache.dart';
import 'package:campus_game_club/features/games/data/fake_games_repository.dart';
import 'package:campus_game_club/main.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopFileCache extends FileCache {
  @override
  Future<void> saveGames(List<JsonMap> items) async {}

  @override
  Future<CachedPayload?> readGames() async => null;
}

void main() {
  testWidgets('App navigates from onboarding to games catalog', (tester) async {
    await tester.pumpWidget(
      CampusGameClubApp(
        repositoryOverride: FakeGamesRepository(delay: Duration.zero),
        cacheOverride: _NoopFileCache(),
      ),
    );

    expect(find.text('Campus Game Club'), findsOneWidget);

    await tester.tap(find.text('Explore Games'));
    await tester.pumpAndSettle();

    expect(find.text('Games Catalog'), findsOneWidget);
    expect(find.text('The Witcher 3: Wild Hunt'), findsOneWidget);
  });
}
