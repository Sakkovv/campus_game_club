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

  static const String mockApiBaseUrl = String.fromEnvironment(
    'MOCKAPI_URL',
    defaultValue: 'https://REPLACE_WITH_YOUR_ID.mockapi.io/api/v1',
  );
}
