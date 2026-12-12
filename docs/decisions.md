# Architecture Decision Records (ADR)

## ADR-001: Single Error Type (`sealed class ApiException`)
- **Problem:** Raw network errors (`SocketException`, `TimeoutException`) and HTTP status codes are hard to handle directly in screens.
- **Decision:** Convert all network and HTTP errors inside `ApiClient` into one `sealed class ApiException` (`UnauthorizedException`, `NotFoundException`, `ServerException`, `NoConnectionException`, `BadResponseException`).
- **Result:** The UI and state layers show clear error messages without depending on `dart:io` or `package:http`.

## ADR-002: App Settings via `AppEnv` (`--dart-define`)
- **Problem:** We need to switch between live servers and offline test data without editing Dart files.
- **Decision:** Store `USE_FAKES`, `APP_ENV`, `CHEAPSHARK_URL`, and `MOCKAPI_URL` in `AppEnv` using `fromEnvironment`.
- **Result:** Adding `--dart-define=USE_FAKES=true` when running the app switches it to offline demo mode.

## ADR-003: Safe JSON Parsing in `Game` and `GameDetail`
- **Problem:** CheapShark API sometimes sends numbers (like `metacriticScore`) as strings or leaves optional fields empty.
- **Decision:** Convert values safely with `toString()` + `int.tryParse()`, check that `gameID` and `title` are not empty, and throw `BadResponseException` if required data is missing.
- **Result:** The app does not crash with `TypeError` when receiving incomplete API data.

## ADR-004: Repository Interface (`GamesRepository`)
- **Problem:** Connecting `GamesNotifier` directly to the HTTP client makes offline demos and widget tests difficult.
- **Decision:** Create `abstract interface class GamesRepository` with two implementations: `HttpGamesRepository` (real API) and `FakeGamesRepository` (in-memory sample games).
- **Result:** State and UI code stay completely independent of where the data comes from.

## ADR-005: Offline Cache (`FileCache`)
- **Problem:** If the user loses internet connection, showing an empty error screen is inconvenient when games were already loaded earlier.
- **Decision:** Save the latest loaded game list and save time (`cachedAt`) to a local JSON file via `FileCache`, and load it back when `NoConnectionException` happens.
- **Result:** Users can still browse previously loaded games offline and see when they were cached.

## ADR-006: Search Delay (Debounce) and Pagination in `GamesNotifier`
- **Problem:** Sending an API request on every typed letter causes too many requests (`429` error) and screen flickering.
- **Decision:** Wait `400 ms` after the user stops typing (`Timer` in `onSearchChanged`) before searching, and block duplicate page requests in `loadMore()`.
- **Result:** Smooth scrolling and stable API usage.

---

# Архитектурные решения (ADR)

## ADR-001: Единая система ошибок (`sealed class ApiException`)
- **Проблема:** Сырые сетевые ошибки (`SocketException`, `TimeoutException`) и HTTP-коды неудобно обрабатывать напрямую на экранах.
- **Решение:** Внутри `ApiClient` все сбои сети и сервера превращаются в один `sealed class ApiException` (`UnauthorizedException`, `NotFoundException`, `ServerException`, `NoConnectionException`, `BadResponseException`).
- **Результат:** Состояние и экраны показывают понятные сообщения пользователю и не зависят от `dart:io` или `package:http`.

## ADR-002: Настройки запуска через `AppEnv` (`--dart-define`)
- **Проблема:** Нужно быстро переключаться между реальным сервером и тестовыми данными без правки кода.
- **Решение:** Вынести `USE_FAKES`, `APP_ENV`, `CHEAPSHARK_URL` и `MOCKAPI_URL` в `AppEnv` через `fromEnvironment`.
- **Результат:** Флаг `--dart-define=USE_FAKES=true` при запуске переводит приложение в автономный демо-режим.

## ADR-003: Безопасный разбор JSON в `Game` и `GameDetail`
- **Проблема:** CheapShark API иногда присылает числа (например, `metacriticScore`) в виде строк или пропускает необязательные поля.
- **Решение:** Парсить числа безопасно через `toString()` + `int.tryParse()`, проверять обязательные поля `gameID` и `title` и выбрасывать `BadResponseException` при битых данных.
- **Результат:** Приложение не падает с ошибкой `TypeError` из-за неожиданных ответов сервера.

## ADR-004: Абстракция репозитория (`GamesRepository`)
- **Проблема:** Прямая привязка `GamesNotifier` к HTTP-клиенту мешает работать без интернета и писать быстрые тесты.
- **Решение:** Сделать общий интерфейс `GamesRepository` и две реализации: `HttpGamesRepository` (реальный API) и `FakeGamesRepository` (локальный список игр).
- **Результат:** Логика состояния и UI не зависят от источника данных.

## ADR-005: Офлайн-кэш каталога (`FileCache`)
- **Проблема:** При потере интернета показывать пустой экран ошибки неудобно, если список игр уже загружался раньше.
- **Решение:** Сохранять последний загруженный список игр и время записи (`cachedAt`) в локальный JSON-файл через `FileCache` и подставлять его при `NoConnectionException`.
- **Результат:** Пользователь может просматривать кэшированный каталог без сети и видит время последнего обновления.

## ADR-006: Задержка поиска (Debounce) и пагинация в `GamesNotifier`
- **Проблема:** Запрос к API на каждую введённую букву перегружает сервер (ошибка `429`) и вызывает мигание списка.
- **Решение:** Запускать поиск через `400 мс` после остановки ввода (`Timer` в `onSearchChanged`) и защитить `loadMore()` от повторных одновременных запросов.
- **Результат:** Плавная прокрутка страниц и предсказуемая нагрузка на API.