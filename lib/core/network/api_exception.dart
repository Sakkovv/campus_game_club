sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Сессия истекла']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Запрашиваемый ресурс не найден']);
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode, [super.message = 'Ошибка сервера']);

  final int statusCode;

  @override
  String toString() => '$message ($statusCode)';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([
    super.message = 'Отсутствует интернет-соединение',
  ]);
}

final class BadResponseException extends ApiException {
  const BadResponseException(
    this.field, [
    super.message = 'Некорректный формат ответа',
  ]);

  final String field;
}
