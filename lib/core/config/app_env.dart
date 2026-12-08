// ВЛАДЕЛЕЦ: Участник А. Временная версия, чтобы ветка Участника Б собиралась.
// При слиянии оставить версию Участника А и перенести в неё поля ниже,
// которые использует Участник Б (mockApiBaseUrl, gitCommit).

/// Флаги окружения, передаваемые через --dart-define.
abstract final class AppEnv {
  /// `--dart-define=USE_FAKES=true` — полностью офлайн-режим.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  /// Проект MockAPI.io «Campus Game Club» (ресурсы lobbies, sessions).
  /// Переопределяется: `--dart-define=MOCKAPI_BASE_URL=...`
  static const String mockApiBaseUrl = String.fromEnvironment(
    'MOCKAPI_BASE_URL',
    defaultValue: 'https://6b1850bd024dcaf4a4c142eb.mockapi.io/api/v1',
  );

  /// `--dart-define=GIT_COMMIT=$(git rev-parse --short HEAD)`
  static const String gitCommit = String.fromEnvironment(
    'GIT_COMMIT',
    defaultValue: 'dev',
  );
}
