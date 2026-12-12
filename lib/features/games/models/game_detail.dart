import '../../../core/network/api_exception.dart';

class GameDetail {
  const GameDetail({
    required this.gameId,
    required this.title,
    required this.thumb,
    required this.cheapestPriceEver,
    required this.dealsCount,
  });

  final String gameId;
  final String title;
  final String thumb;
  final String cheapestPriceEver;
  final int dealsCount;

  factory GameDetail.fromJson(
    Map<String, dynamic> json, {
    required String gameId,
  }) {
    final infoRaw = json['info'];
    if (infoRaw is! Map<String, dynamic>) {
      throw const BadResponseException(
        'info',
        'Некорректный блок info в деталях игры',
      );
    }

    final title = infoRaw['title']?.toString().trim() ?? '';
    if (title.isEmpty) {
      throw const BadResponseException(
        'info.title',
        'Отсутствует название игры',
      );
    }

    final cheapestRaw = json['cheapestPriceEver'];
    final cheapestPrice = cheapestRaw is Map<String, dynamic>
        ? (cheapestRaw['price']?.toString() ?? '0.00')
        : '0.00';

    final dealsRaw = json['deals'];
    final dealsCount = dealsRaw is List ? dealsRaw.length : 0;

    return GameDetail(
      gameId: gameId,
      title: title,
      thumb: infoRaw['thumb']?.toString() ?? '',
      cheapestPriceEver: cheapestPrice,
      dealsCount: dealsCount,
    );
  }
}
