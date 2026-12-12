import 'dart:convert';

import 'package:campus_game_club/core/network/api_exception.dart';
import 'package:campus_game_club/features/lobbies/data/lobbies_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/fakes.dart';

void main() {
  const baseUrl = 'https://test.mockapi.io/api/v1';

  test('маппит HTTP-коды и сбои сети в ApiException', () async {
    Future<Object?> errorFor(http.Client client) async {
      final repo = HttpLobbiesRepository(baseUrl: baseUrl, client: client);
      try {
        await repo.fetchLobbies();
        return null;
      } on ApiException catch (e) {
        return e;
      }
    }

    final e503 = await errorFor(
      MockClient((_) async => http.Response('', 503)),
    );
    expect(
      e503,
      isA<ServerException>().having((e) => e.statusCode, 'code', 503),
    );

    final e404 = await errorFor(
      MockClient((_) async => http.Response('', 404)),
    );
    expect(e404, isA<NotFoundException>());

    final bad = await errorFor(
      MockClient((_) async => http.Response('{}', 200)),
    );
    expect(bad, isA<BadResponseException>());

    final offline = await errorFor(
      MockClient((_) async => throw http.ClientException('offline')),
    );
    expect(offline, isA<NoConnectionException>());
  });

  test('POST /lobbies отправляет JSON без id и парсит ответ', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({...body, 'id': '42'}), 201);
    });
    final repo = HttpLobbiesRepository(baseUrl: baseUrl, client: client);

    final created = await repo.createLobby(buildLobby(id: 'local'));

    expect(captured.method, 'POST');
    expect(captured.url.toString(), '$baseUrl/lobbies');
    expect(jsonDecode(captured.body), isNot(contains('id')));
    expect(created.id, '42');
  });
}
