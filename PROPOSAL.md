# Campus Game Club — Project Proposal

## Problem Statement
Students want to buy PC games on sale and play together, but checking discounts on different websites takes too much time, and finding teammates in random group chats is messy. There is no single place where students can see current game deals and quickly organize a match with classmates.
Студенты хотят покупать компьютерные игры со скидкой и играть вместе, однако отслеживание акций на разных сайтах отнимает слишком много времени, а поиск напарников в случайных групповых чатах сложный процесс. Не существует единой площадки, где студенты могли бы видеть актуальные скидки на игры и быстро договариваться о совместной игре с однокурсниками.
## Target Users
    University students looking for discounted or free PC games.

    Campus gaming club members who want to find teammates and create game lobbies.

## Core Features
1. Welcome Screen (Onboarding): A short intro explaining what the app does.
2. Games Catalog (CheapShark API):
   - List of PC games with current sale price, original price, Metacritic score, and Steam rating.
   - Search bar with a 400 ms delay so requests are sent only after the user stops typing.
   - Automatic loading of the next page when scrolling down.
   - Offline mode using a local JSON cache (`FileCache`) when there is no internet connection.
3. Game Details Screen: Shows the lowest price ever recorded for the game, active store deals count, ratings, and a button to create a lobby for that game.
4. Campus Lobbies (MockAPI.io): Browse open student lobbies, create a new room for a chosen game, and join or leave a team.

## Technical Structure
- `lib/core/` — App settings (`AppEnv`), HTTP client with error handling (`ApiClient`, `ApiException`), and local file cache (`FileCache`).
- `lib/features/games/` — Data models (`Game`, `GameDetail`), repositories (`HttpGamesRepository`, `FakeGamesRepository`), state (`GamesNotifier`), and UI screens.
- `lib/features/lobbies/` — Lobby models, API repository, state management, and lobby screens.
- **Offline / Demo Flag:** Running the app with `--dart-define=USE_FAKES=true` switches to local sample data so the app works without internet access.

