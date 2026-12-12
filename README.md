# Campus Game Club

Android-приложение на Flutter для студентов КБТУ: каталог компьютерных игр
(CheapShark API) и игровые лобби для сбора команды в кампусе (MockAPI.io).

| Участник | GitHub | Зона ответственности |
|---|---|---|
| А | @Sakkovv | `games/`, `core/config`, `core/network`, `core/storage/file_cache.dart` |
| Б | @r4spb3rr1 | `lobbies/`, `profile/`, `core/storage/{secure,prefs}_storage.dart`, `core/theme` |

## Запуск

```bash
flutter pub get

# Полностью офлайн (fakes), сеть не нужна
flutter run --dart-define=USE_FAKES=true

# Боевые API (MockAPI base URL уже зашит по умолчанию в AppEnv)
flutter run --dart-define=GIT_COMMIT=$(git rev-parse --short HEAD)
```

В режиме fakes вход принимает любой никнейм (от 3 символов) и пароль от 4 символов.

### MockAPI.io

Проект «Campus Game Club», base URL: `https://6b1850bd024dcaf4a4c142eb.mockapi.io/api/v1`

| Ресурс | Поля схемы | Эндпоинты |
|---|---|---|
| `lobbies` | `gameId` (String), `hostNickname` (Faker `internet.userName`), `format` (String), `startTime` (Date), `playersNeeded` (Number), `lobbyCode` (String), `note` (String) | `GET /lobbies`, `GET/PUT/DELETE /lobbies/:id`, `POST /lobbies` |
| `sessions` | `nickname` (String), `password` (String), `token` (Faker `git.commitSha`) | `POST /sessions` — MockAPI сам генерирует `token` |

Особенность MockAPI: `GET` по id удалённой записи отвечает `500`, а не `404`.

## Проверки перед PR

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
bash tool/check_layers.sh
```

## Релизная сборка

Release-ключ (`upload`, PKCS12, RSA 2048) хранится у Участника Б вне репозитория.
`android/key.properties` и `*.jks` в git не попадают (`android/.gitignore`);
шаблон — `android/key.properties.example`. Без `key.properties` release
собирается debug-подписью (только для локальной проверки).

```bash
flutter build apk --release --target-platform android-arm64 \
  --obfuscate --split-debug-info=build/app/outputs/symbols \
  --dart-define=GIT_COMMIT=$(git rev-parse --short HEAD)
(cd build/app/outputs && zip -r symbols.zip symbols)
```

APK: `build/app/outputs/flutter-apk/app-release.apk`; символы для деобфускации
стек-трейсов: `build/app/outputs/symbols.zip` — прикладывать к GitHub-релизу.

## Архитектура

- `lib/core` — конфигурация, сеть, хранилища, тема, `LoadStatus`.
- `lib/features/<feature>/{data,models,state,ui}` — UI не импортирует `data/`
  и `core/network/`, работает только через `ChangeNotifier` (проверяет `tool/check_layers.sh`).
- Notifier'ы доступны всем маршрутам через `InheritedNotifier`-скоупы
  (`AuthScope`, `SettingsScope`, `LobbiesScope`).

## Чек-лист критериев

- [x] 9 экранов: Onboarding, каталог, карточка игры (А); вход, список, карточка и форма лобби, профиль, About (Б)
- [x] Два REST API только через `package:http`: CheapShark (каталог) и MockAPI.io (лобби, вход)
- [x] Офлайн-режим `--dart-define=USE_FAKES=true` для всех экранов
- [x] Кэш каталога в файле с плашкой «Данные устарели» при отсутствии сети
- [x] Полный CRUD лобби, связка лобби с игрой (`LobbyWithGame`)
- [x] Адаптивная сетка от 600 px в каталоге и списке лобби
- [x] Светлая и тёмная темы, шрифт 1.5x без overflow
- [x] Подтверждение удаления, блокировка кнопок во время запросов, валидация полей
- [x] Единые состояния `LoadStatus` и обработка `ApiException` (401, 404, 5xx, офлайн)
- [x] Слои не нарушены: `bash tool/check_layers.sh`
- [x] `flutter analyze` без замечаний, `print` не используется
- [x] 28 тестов, весь набор проходит быстрее 15 с
- [x] Подписанный release APK arm64 с обфускацией и архивом символов
- [ ] Точка стыковки 2: кнопка «Собрать команду» в `GameDetailScreen` (Участник А)
- [ ] Проверка APK на телефоне через LTE, скриншот About, демо-видео 2 мин, Postman-скриншоты
- [ ] GitHub-релизы v1.0.0 и v1.1.0
