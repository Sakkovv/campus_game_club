// ВЛАДЕЛЕЦ: Участник А. Временная копия контракта из раздела 5.2 регламента,
// нужна для LobbyWithGame. При слиянии оставить версию Участника А.

class Game {
  final String gameId;
  final String title;
  final String salePrice;
  final String normalPrice;
  final int metacriticScore;
  final String? steamRatingText;
  final String thumb;

  const Game({
    required this.gameId,
    required this.title,
    required this.salePrice,
    required this.normalPrice,
    required this.metacriticScore,
    this.steamRatingText,
    required this.thumb,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      gameId: json['gameID']?.toString() ?? '',
      title: json['title'] as String? ?? 'Unknown Title',
      salePrice: json['salePrice'] as String? ?? '0.00',
      normalPrice: json['normalPrice'] as String? ?? '0.00',
      metacriticScore:
          int.tryParse(json['metacriticScore']?.toString() ?? '') ?? 0,
      steamRatingText: json['steamRatingText'] as String?,
      thumb: json['thumb'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'gameID': gameId,
    'title': title,
    'salePrice': salePrice,
    'normalPrice': normalPrice,
    'metacriticScore': metacriticScore.toString(),
    'steamRatingText': steamRatingText,
    'thumb': thumb,
  };
}
