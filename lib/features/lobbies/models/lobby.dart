/// Игровая комната (ресурс /lobbies в MockAPI.io).
class Lobby {
  final String id;
  final String gameId;
  final String hostNickname;
  final String format;
  final DateTime startTime;
  final int playersNeeded;
  final String lobbyCode;
  final String? note;

  static const List<String> formats = ['Casual', 'Ranked', 'Tournament'];

  const Lobby({
    required this.id,
    required this.gameId,
    required this.hostNickname,
    required this.format,
    required this.startTime,
    required this.playersNeeded,
    required this.lobbyCode,
    this.note,
  });

  factory Lobby.fromJson(Map<String, dynamic> json) {
    return Lobby(
      id: json['id']?.toString() ?? '',
      gameId: json['gameId']?.toString() ?? '',
      hostNickname: json['hostNickname'] as String? ?? 'Anonymous',
      format: json['format'] as String? ?? 'Casual',
      startTime:
          DateTime.tryParse(json['startTime']?.toString() ?? '') ??
          DateTime.now(),
      playersNeeded: int.tryParse(json['playersNeeded']?.toString() ?? '') ?? 1,
      lobbyCode: json['lobbyCode'] as String? ?? 'KBTU-000',
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'gameId': gameId,
    'hostNickname': hostNickname,
    'format': format,
    'startTime': startTime.toIso8601String(),
    'playersNeeded': playersNeeded,
    'lobbyCode': lobbyCode,
    'note': note,
  };

  Lobby copyWith({
    String? id,
    String? gameId,
    String? hostNickname,
    String? format,
    DateTime? startTime,
    int? playersNeeded,
    String? lobbyCode,
    String? note,
  }) {
    return Lobby(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      hostNickname: hostNickname ?? this.hostNickname,
      format: format ?? this.format,
      startTime: startTime ?? this.startTime,
      playersNeeded: playersNeeded ?? this.playersNeeded,
      lobbyCode: lobbyCode ?? this.lobbyCode,
      note: note ?? this.note,
    );
  }
}
