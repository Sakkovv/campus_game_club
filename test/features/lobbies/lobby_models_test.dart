import 'package:campus_game_club/features/games/models/game.dart';
import 'package:campus_game_club/features/lobbies/models/lobby.dart';
import 'package:campus_game_club/features/lobbies/models/lobby_with_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Lobby', () {
    test('fromJson парсит полный ответ MockAPI', () {
      final lobby = Lobby.fromJson({
        'id': '7',
        'gameId': 612,
        'hostNickname': 'aidana',
        'format': 'Ranked',
        'startTime': '2026-12-10T18:00:00.000Z',
        'playersNeeded': '5',
        'lobbyCode': 'KBTU-777',
        'note': 'B-корпус',
      });

      expect(lobby.id, '7');
      expect(lobby.gameId, '612');
      expect(lobby.format, 'Ranked');
      expect(lobby.startTime, DateTime.utc(2026, 12, 10, 18));
      expect(lobby.playersNeeded, 5);
      expect(lobby.lobbyCode, 'KBTU-777');
      expect(lobby.note, 'B-корпус');
    });

    test('fromJson подставляет значения по умолчанию для битых полей', () {
      final lobby = Lobby.fromJson({
        'startTime': 'not-a-date',
        'playersNeeded': 'many',
      });

      expect(lobby.id, '');
      expect(lobby.hostNickname, 'Anonymous');
      expect(lobby.format, 'Casual');
      expect(lobby.playersNeeded, 1);
      expect(lobby.lobbyCode, 'KBTU-000');
      expect(lobby.note, isNull);
    });

    test('toJson -> fromJson сохраняет данные', () {
      final original = Lobby(
        id: '3',
        gameId: '219',
        hostNickname: 'dana',
        format: 'Tournament',
        startTime: DateTime.utc(2026, 12, 12, 9, 30),
        playersNeeded: 8,
        lobbyCode: 'KBTU-303',
        note: 'финал',
      );

      final restored = Lobby.fromJson(original.toJson());

      expect(restored.toJson(), original.toJson());
    });
  });

  group('LobbyWithGame', () {
    final lobby = Lobby.fromJson({'id': '1', 'gameId': '612'});

    test('берёт название и обложку из игры', () {
      const game = Game(
        gameId: '612',
        title: 'Portal 2',
        salePrice: '1.99',
        normalPrice: '9.99',
        metacriticScore: 95,
        steamRatingText: null,
        thumb: 'https://img/portal.jpg',
      );
      final item = LobbyWithGame(lobby: lobby, game: game);

      expect(item.gameTitle, 'Portal 2');
      expect(item.gameThumb, 'https://img/portal.jpg');
    });

    test('без игры показывает fallback по gameId', () {
      final item = LobbyWithGame(lobby: lobby);

      expect(item.gameTitle, 'Game #612');
      expect(item.gameThumb, isEmpty);
    });
  });
}
