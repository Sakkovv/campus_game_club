# Changelog

Формат — [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/),
версии — [SemVer](https://semver.org/lang/ru/).

## [Unreleased]

### Changed
- Слиты модули Участника А (каталог, онбординг, `ApiClient`) с лобби и профилем:
  Onboarding → Login → нижняя навигация «Игры / Лобби / Профиль».
- Лобби показывают название и обложку игры из каталога (`lookupGame`).
- Флаг адреса MockAPI переименован в `MOCKAPI_URL`.

### Added
- `FileCache` — локальный JSON-кэш каталога игр с меткой `cachedAt` (Участник А).
- `SecureStorage` (токен `auth_token`) и `PrefsStorage` (`seen_onboarding`,
  `nickname`, `is_dark_mode`, `avatar_path`).
- `AppTheme` — светлая и тёмная темы Material 3, переключение в профиле.
- Модуль лобби: модели `Lobby`, `LobbyWithGame`; `LobbiesRepository`
  (Fake in-memory и HTTP для MockAPI.io `/lobbies`); `LobbiesNotifier` с полным CRUD,
  фильтром по формату и связыванием лобби с играми.
- Экраны `LobbiesListScreen` (адаптивные 2 колонки при ширине ≥ 600 px,
  офлайн-заглушка и экран 5xx с Retry), `LobbyDetailScreen` (копирование кода
  в буфер, удаление с подтверждением), `LobbyFormScreen` (создание/редактирование,
  валидация, блокировка кнопки во время запроса).
- Модуль профиля: `AuthRepository` (Fake и HTTP `POST /sessions`), `AuthNotifier`,
  `SettingsNotifier`; экраны `LoginScreen`, `ProfileSettingsScreen`
  (аватар через `image_picker`, никнейм, тема), `AboutScreen` (версия, сборка, коммит).
- `AuthGate` и нижняя навигация на 3 раздела в `lib/app.dart`.
- Подпись release-сборки через `android/key.properties`; разрешение `INTERNET`.
- Проект MockAPI.io (`lobbies`, `sessions`); base URL по умолчанию в `AppEnv`.
- Тесты лобби и профиля: модели, CRUD в notifier, маппинг HTTP-ошибок,
  widget-тесты списка лобби (503, офлайн, 2 колонки), формы (шрифт 1.5x), AuthGate.

## [1.0.0] — _готовится_

Состав: 6 рабочих экранов (вход, список/карточка/форма лобби, профиль, About),
19 автотестов, подписанный APK arm64-v8a с обфускацией. Работает как с
`--dart-define=USE_FAKES=true`, так и с MockAPI.io.

Перед публикацией: слить ветки участников, собрать APK с итоговым коммитом,
проверить установку на телефоне, создать тег `v1.0.0` и GitHub Release с
`app-release.apk` и `symbols.zip`.
