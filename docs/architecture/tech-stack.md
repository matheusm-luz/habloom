# Tech stack

## Version policy

- Flutter **stable** channel. Pin the SDK range in `pubspec.yaml` (`environment: sdk`, `flutter`) and record the exact version in `.fvmrc` / README once scaffolded.
- Use caret ranges (`^x.y.z`) and commit `pubspec.lock`.
- Upgrade dependencies in dedicated `chore(deps): ...` commits; run the full quality gate after.
- Adding a new runtime dependency: justify it in the spec's `plan.md`. Replacing a core choice below needs an ADR.

## Runtime dependencies

| Package | Purpose | ADR |
|---|---|---|
| `flutter_riverpod`, `riverpod_annotation` | State management + DI | [0003](../adr/0003-riverpod-go-router.md) |
| `go_router` | Declarative routing, bottom-nav shell | [0003](../adr/0003-riverpod-go-router.md) |
| `drift`, `drift_flutter`, `sqlite3_flutter_libs` | Local SQLite DB | [0002](../adr/0002-local-first-drift.md) |
| `freezed_annotation`, `json_annotation` | Immutable models, JSON | |
| `uuid` | UUIDv7 ids | [0002](../adr/0002-local-first-drift.md) |
| `flutter_localizations`, `intl` | i18n, date/number formatting | [0007](../adr/0007-i18n-ptbr-primary-enus-secondary.md) |
| `fl_chart` | Line/bar charts | |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | Local reminders | |
| `lucide_icons_flutter` | Stroke icon set | |
| `path_provider`, `share_plus`, `file_picker` | Backup export/import | |

## Dev dependencies

| Package | Purpose |
|---|---|
| `build_runner` | Code generation |
| `drift_dev` | Drift codegen + schema dumps / migration tests |
| `freezed`, `json_serializable` | Model codegen |
| `riverpod_generator`, `riverpod_lint`, `custom_lint` | Provider codegen + lint rules |
| `very_good_analysis` | Strict lint rules |
| `mocktail` | Mocks/fakes |
| `alchemist` (or built-in `matchesGoldenFile`) | Golden tests |
| `integration_test` (SDK) | End-to-end tests |

## Tooling

- IDE: Android Studio or VS Code with the Flutter/Dart plugins.
- Optional: FVM to pin the Flutter version per project.
- CI: GitHub Actions ([.github/workflows/ci.yml](../../.github/workflows/ci.yml)).

## Phase 2 (not installed in MVP)

`supabase_flutter`, `google_sign_in`, `sign_in_with_apple`, `home_widget`, crash reporting (to be decided by ADR).
