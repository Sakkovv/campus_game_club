// ВЛАДЕЛЕЦ: Участник А. Временная копия контракта из раздела 7.2 регламента,
// чтобы ветка Участника Б собиралась. При слиянии оставить версию Участника А.

sealed class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Сессия истекла']);
}

class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Запрашиваемый ресурс не найден']);
}

class ServerException extends ApiException {
  final int statusCode;
  const ServerException(this.statusCode, [super.message = 'Ошибка сервера']);
}

class NoConnectionException extends ApiException {
  const NoConnectionException([
    super.message = 'Отсутствует интернет-соединение',
  ]);
}

class BadResponseException extends ApiException {
  final String field;
  const BadResponseException(
    this.field, [
    super.message = 'Некорректный формат ответа',
  ]);
}
