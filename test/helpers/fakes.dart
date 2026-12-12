import 'package:campus_game_club/core/network/api_exception.dart';
import 'package:campus_game_club/core/storage/secure_storage.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:campus_game_club/features/lobbies/models/lobby.dart';

/// SecureStorage в памяти — без платформенного канала.
class MemorySecureStorage implements SecureStorage {
  MemorySecureStorage([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clearToken() async => token = null;
}

/// Репозиторий, который первые [failures] раз отвечает ошибкой.
class FlakyLobbiesRepository implements LobbiesRepository {
  FlakyLobbiesRepository(this._inner, {this.failures = 1, ApiException? error})
    : error = error ?? const ServerException(503);

  final LobbiesRepository _inner;
  final ApiException error;
  int failures;
  int fetchCalls = 0;

  @override
  Future<List<Lobby>> fetchLobbies() async {
    fetchCalls++;
    if (failures > 0) {
      failures--;
      throw error;
    }
    return _inner.fetchLobbies();
  }

  @override
  Future<Lobby> createLobby(Lobby lobby) => _inner.createLobby(lobby);

  @override
  Future<Lobby> updateLobby(Lobby lobby) => _inner.updateLobby(lobby);

  @override
  Future<void> deleteLobby(String id) => _inner.deleteLobby(id);
}

Lobby buildLobby({
  String id = '1',
  String gameId = '612',
  String format = 'Casual',
  DateTime? startTime,
}) {
  return Lobby(
    id: id,
    gameId: gameId,
    hostNickname: 'host$id',
    format: format,
    startTime: startTime ?? DateTime.utc(2026, 12, 10, 18),
    playersNeeded: 4,
    lobbyCode: 'KBTU-123',
  );
}
