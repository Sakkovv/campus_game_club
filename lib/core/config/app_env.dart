class AppEnv {
  const AppEnv._();

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const String envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'prod',
  );

  static const String cheapSharkBaseUrl = String.fromEnvironment(
    'CHEAPSHARK_URL',
    defaultValue: 'https://www.cheapshark.com/api/1.0',
  );

  /// Проект MockAPI.io «Campus Game Club» (ресурсы lobbies, sessions).
  static const String mockApiBaseUrl = String.fromEnvironment(
    'MOCKAPI_URL',
    defaultValue: 'https://6b1850bd024dcaf4a4c142eb.mockapi.io/api/v1',
  );

  /// Короткий хеш коммита для экрана About:
  /// `--dart-define=GIT_COMMIT=$(git rev-parse --short HEAD)`.
  static const String gitCommit = String.fromEnvironment(
    'GIT_COMMIT',
    defaultValue: 'dev',
  );
}
