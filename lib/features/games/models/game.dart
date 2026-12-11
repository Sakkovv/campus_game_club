import '../../../core/network/api_exception.dart';

class Game {
  const Game({
    required this.gameId,
    required this.title,
    required this.salePrice,
    required this.normalPrice,
    required this.metacriticScore,
    required this.steamRatingText,
    required this.thumb,
  });

  final String gameId;
  final String title;
  final String salePrice;
  final String normalPrice;
  final int metacriticScore;
  final String? steamRatingText;
  final String thumb;

  factory Game.fromJson(Map<String, dynamic> json) {
    final gameId = json['gameID']?.toString().trim() ?? '';
    final title = json['title']?.toString().trim() ?? '';

    if (gameId.isEmpty) {
      throw const BadResponseException('gameID', 'Отсутствует ID игры');
    }
    if (title.isEmpty) {
      throw const BadResponseException('title', 'Отсутствует название игры');
    }

    return Game(
      gameId: gameId,
      title: title,
      salePrice: json['salePrice']?.toString() ?? '0.00',
      normalPrice: json['normalPrice']?.toString() ?? '0.00',
      metacriticScore:
          int.tryParse(json['metacriticScore']?.toString() ?? '') ?? 0,
      steamRatingText: json['steamRatingText']?.toString(),
      thumb: json['thumb']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'gameID': gameId,
      'title': title,
      'salePrice': salePrice,
      'normalPrice': normalPrice,
      'metacriticScore': metacriticScore.toString(),
      'steamRatingText': steamRatingText,
      'thumb': thumb,
    };
  }
}
