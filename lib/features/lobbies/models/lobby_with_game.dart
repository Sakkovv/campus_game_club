import '../../games/models/game.dart';
import 'lobby.dart';

/// Составная сущность: лобби и (если найдена) игра из каталога.
class LobbyWithGame {
  final Lobby lobby;
  final Game? game;

  const LobbyWithGame({required this.lobby, this.game});

  String get gameTitle => game?.title ?? 'Game #${lobby.gameId}';
  String get gameThumb => game?.thumb ?? '';
}
