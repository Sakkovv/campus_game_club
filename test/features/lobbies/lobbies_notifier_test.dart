import 'package:campus_game_club/core/network/api_exception.dart';
import 'package:campus_game_club/core/state/load_status.dart';
import 'package:campus_game_club/features/games/models/game.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:campus_game_club/features/lobbies/state/lobbies_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  test('load: данные сортируются по времени, пустой список -> empty', () async {
    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(
        seed: [
          buildLobby(id: 'late', startTime: DateTime.utc(2026, 12, 20)),
          buildLobby(id: 'early', startTime: DateTime.utc(2026, 12, 9)),
        ],
      ),
    );

    await notifier.load();
    expect(notifier.status, LoadStatus.data);
    expect(notifier.items.map((i) => i.lobby.id), ['early', 'late']);

    final empty = LobbiesNotifier(repository: FakeLobbiesRepository(seed: []));
    await empty.load();
    expect(empty.status, LoadStatus.empty);
  });

  test('CRUD: create, update и delete меняют список', () async {
    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(seed: []),
    );
    await notifier.load();

    expect(await notifier.createLobby(buildLobby(id: '')), isTrue);
    expect(notifier.status, LoadStatus.data);
    final created = notifier.items.single.lobby;
    expect(created.id, isNotEmpty);

    expect(
      await notifier.updateLobby(created.copyWith(format: 'Ranked')),
      isTrue,
    );
    expect(notifier.findById(created.id)?.lobby.format, 'Ranked');

    expect(await notifier.deleteLobby(created.id), isTrue);
    expect(notifier.items, isEmpty);
    expect(notifier.status, LoadStatus.empty);
    expect(notifier.isMutating, isFalse);
  });

  test('ошибка удаления несуществующего лобби не роняет список', () async {
    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(seed: [buildLobby()]),
    );
    await notifier.load();

    expect(await notifier.deleteLobby('missing'), isFalse);
    expect(notifier.errorKind, LobbiesErrorKind.notFound);
    expect(notifier.items, hasLength(1));
    expect(notifier.status, LoadStatus.data);
  });

  test('503 переводит в error с кодом, 401 вызывает onUnauthorized', () async {
    final server = LobbiesNotifier(
      repository: FlakyLobbiesRepository(FakeLobbiesRepository()),
    );
    await server.load();
    expect(server.status, LoadStatus.error);
    expect(server.errorKind, LobbiesErrorKind.server);
    expect(server.errorCode, 503);

    var unauthorizedCalls = 0;
    final auth = LobbiesNotifier(
      repository: FlakyLobbiesRepository(
        FakeLobbiesRepository(),
        error: const UnauthorizedException(),
      ),
      onUnauthorized: () => unauthorizedCalls++,
    );
    await auth.load();
    expect(auth.errorKind, LobbiesErrorKind.unauthorized);
    expect(unauthorizedCalls, 1);
  });

  test('связывает лобби с игрой и кэширует поиск по gameId', () async {
    var lookups = 0;
    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(
        seed: [
          buildLobby(id: '1'),
          buildLobby(id: '2'),
        ],
      ),
      gameLookup: (id) async {
        lookups++;
        return Game(
          gameId: id,
          title: 'Portal 2',
          salePrice: '1.99',
          normalPrice: '9.99',
          metacriticScore: 95,
          steamRatingText: null,
          thumb: '',
        );
      },
    );

    await notifier.load();

    expect(notifier.items.map((i) => i.gameTitle), everyElement('Portal 2'));
    expect(lookups, 1);
  });

  test('фильтр по формату', () async {
    final notifier = LobbiesNotifier(
      repository: FakeLobbiesRepository(
        seed: [
          buildLobby(id: '1', format: 'Casual'),
          buildLobby(id: '2', format: 'Ranked'),
        ],
      ),
    );
    await notifier.load();

    notifier.setFormatFilter('Ranked');
    expect(notifier.items.map((i) => i.lobby.id), ['2']);
    notifier.setFormatFilter(null);
    expect(notifier.items, hasLength(2));
  });
}
