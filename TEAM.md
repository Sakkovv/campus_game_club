# Team & Responsibilities

## Members

- **Zhumabek Askerbekuly (`@Sakkovv`)**
- **Kadyrov Magzhan (`@r4spb3rr1`)**

## Ownership Matrix

| Area | Owner | Key Deliverables |
| --- | --- | --- |
| Core Network & Environment | `@Sakkovv` | `AppEnv`, `ApiClient`, `ApiException` (`sealed class`) |
| Local File Storage | `@Sakkovv` | `FileCache` (`path_provider` JSON cache with `cachedAt`) |
| Games Catalog Feature | `@Sakkovv` | `Game`, `GameDetail`, `GamesRepository` (`Http` & `Fake`), `GamesNotifier`, `OnboardingScreen`, `GamesCatalogScreen`, `GameDetailScreen` |
| Lobbies & Matchmaking Feature | `@r4spb3rr1` | Lobby models, MockAPI repository, lobbies state, create/join lobby screens |
| Architecture Guard & Docs | `@Sakkovv` | `PROPOSAL.md`, `TEAM.md`, `docs/decisions.md`, `tool/check_layers.sh` |
| Testing & Final Integration | Shared | Unit/widget tests for both modules, `lib/main.dart` navigation wiring |

## Git Workflow
- Feature branches (`feat/*`) merged into `main` via Pull Requests after `dart format`, `flutter analyze`, and review.