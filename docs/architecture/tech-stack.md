# Tech stack

## Version policy

- Flutter **stable** channel, pinned to **3.47.7** (Dart 3.13.5) in `.fvmrc`. CI reads the version from `.fvmrc`; the README records it. Bump it in a dedicated `chore(deps)` commit.
- Use caret ranges (`^x.y.z`) and commit `pubspec.lock`.
- Upgrade dependencies in dedicated `chore(deps): ...` commits; run the full quality gate after.
- Adding a new runtime dependency: justify it in the spec's `plan.md`. Replacing a core choice below needs an ADR.

## Runtime dependencies

| Package | Purpose | ADR |
|---|---|---|
| `flutter_riverpod`, `riverpod_annotation` | State management + DI | [0003](../adr/0003-riverpod-go-router.md) |
| `go_router` | Declarative routing, bottom-nav shell | [0003](../adr/0003-riverpod-go-router.md) |
| `drift`, `drift_flutter` | Local SQLite DB (`drift_flutter` 0.3+ bundles SQLite through `sqlite3` build hooks; `sqlite3_flutter_libs` is no longer needed) | [0002](../adr/0002-local-first-drift.md) |
| `freezed_annotation`, `json_annotation` | Immutable models, JSON | |
| `uuid` | UUIDv7 ids | [0002](../adr/0002-local-first-drift.md) |
| `meta` | `@immutable` on pure-Dart value objects | |
| `flutter_localizations`, `intl` | i18n, date/number formatting | [0007](../adr/0007-i18n-ptbr-primary-enus-secondary.md) |
| `fl_chart` | Line/bar charts | |
| `flutter_local_notifications` (22.3), `timezone` (0.11), `flutter_timezone` (5.1) | Local reminders (spec 006): one-shot inexact notifications in local wall-clock time, the "Marcar como feito" action in a background isolate, boot rescheduling. The plugin needs Android core library desugaring (`desugar_jdk_libs` 2.1.5 in `android/app/build.gradle.kts`) | |
| `lucide_icons_flutter` | Stroke icon set | |
| `package_info_plus` (10.2) | About (spec 009): the installed `versionName` / `versionCode`, behind `AppInfoSource` | |
| `url_launcher` (6.3) | About (spec 009): opens the privacy policy in the browser (`LaunchMode.externalApplication`), behind `LinkOpener`; a `false` result or `PlatformException` shows "Não foi possível abrir o link." | |
| `file_picker` (13.3) | Backup export/import (spec 007): `FilePicker.saveFile` ("save as" through the Android Storage Access Framework, so it reaches local storage and Drive with no storage permission) and `FilePicker.pickFile` + `PlatformFile.readAsBytes`. `path_provider` and `share_plus` are not used: the picker writes and reads the chosen location, and there is no share sheet | |

## Dev dependencies

| Package | Purpose |
|---|---|
| `build_runner` | Code generation |
| `drift_dev` | Drift codegen + schema dumps / migration tests |
| `freezed`, `json_serializable` | Model codegen |
| `riverpod_generator`, `riverpod_lint` | Provider codegen + lint rules (see [Lints](#lints)) |
| `very_good_analysis` | Strict lint rules |
| `mocktail` | Mocks/fakes |
| `plugin_platform_interface`, `url_launcher_platform_interface` | Test only: fake `UrlLauncherPlatform` in `url_launcher_link_opener_test.dart` (both already come with `url_launcher`; declared so the test may import them) |
| `alchemist` (or built-in `matchesGoldenFile`) | Golden tests |
| `integration_test` (SDK) | End-to-end tests |

## Lints

- `analysis_options.yaml` includes `very_good_analysis` and disables `public_member_api_docs` (this is an app, not a published package). Generated files are excluded.
- `riverpod_lint` 3.x is an `analysis_server_plugin`, enabled under `plugins:` in `analysis_options.yaml` (no `custom_lint`). **`dart analyze` runs it; `flutter analyze` does not load analyzer plugins.** CI runs both; run both locally too.

## Generated code policy

Generated code is **committed**: `*.g.dart`, `*.freezed.dart`, `lib/l10n/gen/`, `drift_schemas/` and `test/core/db/generated/`. Agents and reviewers can read the generated APIs without running codegen. CI reruns `build_runner` and `gen-l10n` and fails if the working tree changes, so stale generated code cannot be merged.

After changing annotated code or ARB files, run:

```bash
dart run build_runner build -d
flutter gen-l10n
```

After a schema change (new `schemaVersion`), also run `dart run drift_dev make-migrations` and commit the new schema dump.

## Tooling

- IDE: Android Studio or VS Code with the Flutter/Dart plugins.
- Optional: FVM to pin the Flutter version per project.
- CI: GitHub Actions ([.github/workflows/ci.yml](../../.github/workflows/ci.yml)).

## Phase 2 (not installed in MVP)

`supabase_flutter`, `google_sign_in`, `sign_in_with_apple`, `home_widget`, crash reporting (to be decided by ADR).
