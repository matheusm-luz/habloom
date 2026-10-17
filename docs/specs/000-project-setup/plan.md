# 000. Project setup: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

Scaffold the Flutter app in the repo root with `flutter create --org app.habloom --project-name habloom --platforms android,ios .`, then replace the generated counter app with the layered skeleton from [architecture/overview.md](../../architecture/overview.md). The skeleton includes the theme tokens, gen-l10n, a go_router `StatefulShellRoute.indexedStack` with three placeholder tabs, and the shared `core/` building blocks (`Clock`/`LocalDate`, UUIDv7, an empty Drift `AppDatabase`). All of them are exposed as Riverpod providers so tests can override them.

Key decisions:

- **Toolchain pin:** Flutter `3.47.7` (stable, the current local version) goes in `.fvmrc`. CI reads it with `jq` and passes it to `subosito/flutter-action` as `flutter-version` (the action's `flutter-version-file` parses `pubspec.yaml`, not `.fvmrc`). The README records the version.
- **Generated code is committed** (`*.g.dart`, `*.freezed.dart`, gen-l10n output, drift schema dumps). CI regenerates it and fails if `git diff --exit-code` is not clean. This keeps the DoD item "generated code is up to date" mechanically checked, and agents can read the generated APIs without running codegen first.
- **Locale fallback** is a pure function `resolveAppLocale(Locale? deviceLocale)` that returns `en` only when the device language is `en`, and `pt` (pt-BR) otherwise. It is used as `MaterialApp.localeResolutionCallback`. Flutter's default resolution would pick a supported locale by list order, which is fragile, so we don't rely on it.
- **`core/` files that domain code may import stay pure Dart.** `clock.dart`, `local_date.dart` and `id_generator.dart` have no Flutter or Riverpod imports. Their providers live in separate `*_provider.dart` files so `domain/` can import the types without pulling in Riverpod (rule 4.2).
- **ARB parity** is checked by a small Dart tool (`tool/check_arb_parity.dart`) that compares top-level non-`@` keys. It replaces the current `grep` step, which would also count keys nested inside `@` metadata (`placeholders`). It also runs as a unit test, so a mismatch fails `flutter test` locally as well as in CI.
- **Fonts:** static TTF weights (400/500/600/700) of Bricolage Grotesque and DM Sans from Google Fonts, plus `OFL.txt`. Static files are used instead of variable fonts so that `FontWeight` maps reliably on every Android version.

## Data model changes

- New `AppDatabase` (`lib/core/db/app_database.dart`) with **no tables** and `schemaVersion = 1`. `MigrationStrategy` has only the default `onCreate`. There are no upgrade steps yet.
- `build.yaml` configures drift with `databases: {default: lib/core/db/app_database.dart}`, `schema_dir: drift_schemas/` and `test_dir: test/core/db/generated/`. The v1 schema dump is generated with `dart run drift_dev make-migrations` and committed as `drift_schemas/default/drift_schema_v1.json`, so spec 001's v2 migration test has a baseline.
- Migration test: there is no migration in v1. `test/core/db/app_database_test.dart` opens the in-memory DB, asserts `schemaVersion == 1` and runs `validateDatabaseSchema()` (`drift_dev/api/migrations_native.dart`). The generated `test/core/db/generated/` helpers are committed for later specs. (With only v1, `make-migrations` generates no helpers yet; they appear with v2.)
- The connection uses `drift_flutter`'s `driftDatabase(name: 'habloom')`, which creates `habloom.sqlite` in the app documents dir (`app_flutter/` on Android).
- Export format: no impact.

## Files

| Layer | File | Change |
|---|---|---|
| root | `pubspec.yaml`, `pubspec.lock` | new: deps (below), `flutter: generate: true`, `fonts:` (families `BricolageGrotesque`, `DMSans`) |
| root | `analysis_options.yaml` | new: `include: package:very_good_analysis/analysis_options.yaml`; excludes `**/*.g.dart`, `**/*.freezed.dart`, `lib/l10n/gen/**`, `test/core/db/generated/**`; riverpod_lint plugin; disables `public_member_api_docs` (app, not a published package) |
| root | `build.yaml` | new: drift options (schema dir, test dir) |
| root | `l10n.yaml` | new: `arb-dir: lib/l10n`, `template-arb-file: app_pt.arb`, `output-dir: lib/l10n/gen`, `output-localization-file: app_localizations.dart`, `nullable-getter: false` |
| root | `.fvmrc`, `README.md` | new / modify: pin and document Flutter 3.47.7 and the setup commands |
| root | `.gitignore` | modify: merge `flutter create` entries; keep generated Dart files tracked |
| root | `drift_schemas/default/drift_schema_v1.json` | new (generated) |
| tool | `tool/check_arb_parity.dart` | new: `arbKeyDiff(Map, Map)` + `main()` exit code 1 with a readable diff |
| assets | `assets/fonts/BricolageGrotesque-{Regular,Medium,SemiBold,Bold}.ttf`, `DMSans-{Regular,Medium,SemiBold,Bold}.ttf`, `OFL.txt` | new |
| app | `lib/main.dart` | new: `ensureInitialized`, `runApp(ProviderScope(child: HabloomApp()))` |
| app | `lib/app/app.dart` | new: `HabloomApp` (`ConsumerWidget`) → `MaterialApp.router` with theme, `AppLocalizations` delegates, `supportedLocales`, `localeResolutionCallback: resolveAppLocale`, `onGenerateTitle`; watches `appDatabaseProvider` so the DB opens at startup |
| app | `lib/app/locale_resolution.dart` | new: `resolveAppLocale` |
| app | `lib/app/router.dart` | new: `routerProvider`; routes `/today`, `/agenda`, `/metrics`; `initialLocation: '/today'`; `StatefulShellRoute.indexedStack` |
| app | `lib/app/home_shell.dart` | new: `HomeShell` scaffold with Material 3 `NavigationBar` driven by `StatefulNavigationShell.goBranch` |
| theme | `lib/app/theme/app_colors.dart` | new: the 8 color tokens (the **only** file with hex literals) |
| theme | `lib/app/theme/habloom_colors.dart` | new: `HabloomColors extends ThemeExtension` (copyWith/lerp) + `context.habloomColors` extension |
| theme | `lib/app/theme/app_typography.dart` | new: font family constants; `TextTheme` with display/headline/title in Bricolage and body/label in DM Sans |
| theme | `lib/app/theme/app_spacing.dart` | new: `AppSpacing` (4…48), `AppRadius` (8, 16, 24, full), `AppSizes.minTouchTarget = 48` |
| theme | `lib/app/theme/app_theme.dart` | new: `buildAppTheme()`: explicit `ColorScheme.light`, `scaffoldBackgroundColor: background`, `fontFamily: DMSans`, `NavigationBarTheme`, `HabloomColors` extension |
| core | `lib/core/time/clock.dart` | new: `abstract interface class Clock { DateTime now(); }`, `SystemClock`, `FixedClock`, `extension ClockToday on Clock { LocalDate today(); }` |
| core | `lib/core/time/local_date.dart` | new: immutable `LocalDate(year, month, day)` with validation, `fromDateTime`, `parse`/`tryParse` (`yyyy-MM-dd`), `toIsoString`/`toString`, `plusDays`/`minusDays`, `daysUntil`, `weekday` (ISO, Mon=1…Sun=7), `Comparable`, `isBefore`/`isAfter`, `==`/`hashCode`. Arithmetic goes through `DateTime.utc` to avoid DST |
| core | `lib/core/time/clock_provider.dart` | new: `clockProvider` |
| core | `lib/core/ids/id_generator.dart` | new: `abstract interface class IdGenerator { String newId(); }`, `UuidV7IdGenerator` (monotonic: 12-bit counter in `rand_a` per RFC 9562 method 1, because `uuid`'s plain v7 is random within a millisecond) |
| core | `lib/core/ids/id_generator_provider.dart` | new: `idGeneratorProvider` |
| core | `lib/core/db/app_database.dart` | new: `@DriftDatabase()` `AppDatabase(QueryExecutor)`, `schemaVersion => 1`, `migration` |
| core | `lib/core/db/connection.dart` | new: `openAppDatabaseConnection()` using `driftDatabase(name: 'habloom')` |
| core | `lib/core/db/app_database_provider.dart` | new: `appDatabaseProvider` (closes the DB on dispose) |
| core | `lib/core/widgets/placeholder_view.dart` | new: centered title + "coming soon" text, used by the three placeholder screens |
| presentation | `lib/features/habits/presentation/today_screen.dart` | new: placeholder `TodayScreen` |
| presentation | `lib/features/agenda/presentation/agenda_screen.dart` | new: placeholder `AgendaScreen` |
| presentation | `lib/features/metrics/presentation/metrics_screen.dart` | new: placeholder `MetricsScreen` |
| l10n | `lib/l10n/app_pt.arb`, `lib/l10n/app_en.arb` | new keys (below) |
| l10n | `lib/l10n/gen/*` | new (generated) |
| android | `android/app/build.gradle.kts` | modify: `minSdk = 24`; `applicationId = "app.habloom.habloom"` |
| android | `android/app/src/main/AndroidManifest.xml` | modify: `android:label="Habloom"`, `android:allowBackup="true"`, `android:fullBackupContent="@xml/backup_rules"`, `android:dataExtractionRules="@xml/data_extraction_rules"` |
| android | `android/app/src/main/res/xml/backup_rules.xml`, `data_extraction_rules.xml` | new: include `root` domain `app_flutter/habloom.sqlite` (cloud backup and device transfer). Flutter's documents dir is `/data/data/<pkg>/app_flutter`, under `root`, not `file` (`files/`) |
| ci | `.github/workflows/ci.yml` | modify: drop the "project exists" guard; pin Flutter via `.fvmrc`; `actions/setup-java` (temurin 17); codegen staleness check (`git status --porcelain` must be empty, which also catches new untracked files); `dart run tool/check_arb_parity.dart` replaces the grep step; `dart analyze --fatal-infos` next to `flutter analyze`, because riverpod_lint 3.x is an analyzer plugin that only `dart analyze` loads (no custom_lint) |
| docs | `docs/architecture/tech-stack.md`, `docs/specs/README.md` | modify: record the Flutter version and the generated-code policy; spec index status |

Feature folders contain only `presentation/` for now (ADR 0004: empty layers are omitted). The generated `test/widget_test.dart` and the counter `main.dart` are deleted.

## Providers and state

All providers use `riverpod_generator` with `keepAlive: true` (app-lifetime singletons):

| Provider | Type | Exposes | Test override |
|---|---|---|---|
| `clockProvider` | `Provider<Clock>` | `SystemClock()` | `FixedClock(DateTime(2026, 10, 15, 9))` |
| `idGeneratorProvider` | `Provider<IdGenerator>` | `UuidV7IdGenerator()` | deterministic fake when needed |
| `appDatabaseProvider` | `Provider<AppDatabase>` | `AppDatabase(openAppDatabaseConnection())`, `ref.onDispose(db.close)` | `AppDatabase(NativeDatabase.memory())` |
| `routerProvider` | `Provider<GoRouter>` | the shell router | — |

There is no application-layer state yet. Tab state is kept by `StatefulShellRoute.indexedStack`, which keeps one `Navigator` per branch alive.

## l10n keys

| Key | pt-BR (`app_pt.arb`, template) | en-US (`app_en.arb`) |
|---|---|---|
| `appTitle` | Habloom | Habloom |
| `navToday` | Hoje | Today |
| `navAgenda` | Agenda | Agenda |
| `navMetrics` | Métricas | Metrics |
| `placeholderComingSoon` | Em breve por aqui. | Coming soon. |

Each key has an `@key` description in the template. The screen titles reuse the `nav*` keys.

## New dependencies

All of these come from [tech-stack.md](../../architecture/tech-stack.md). Versions are the latest resolved by `flutter pub add` on Flutter 3.47.7 (caret ranges), and `pubspec.lock` is committed.

| Package | Kind | Why |
|---|---|---|
| `flutter_riverpod`, `riverpod_annotation` | runtime | State/DI (ADR 0003) |
| `go_router` | runtime | Shell navigation (ADR 0003) |
| `drift`, `drift_flutter` (+ `sqlite3_flutter_libs` if the drift_flutter version still requires it) | runtime | DB (ADR 0002) |
| `uuid` | runtime | UUIDv7 (`Uuid().v7()`) |
| `meta` | runtime | `@immutable` on pure-Dart value objects (`LocalDate`), required by very_good_analysis's `avoid_equals_and_hash_code_on_mutable_classes`. Pure Dart, so allowed in `domain/` |
| `flutter_localizations` (SDK), `intl` | runtime | gen-l10n (ADR 0007) |
| `freezed_annotation`, `json_annotation` | runtime | Model codegen used from spec 001. Added now as the spec lists them |
| `lucide_icons_flutter` | runtime | Stroke icons for the bottom bar (AGENTS.md rule 11). Not in the spec's dependency list, but required by its "stroke icons" scope item. Material `*_outlined` icons are the alternative, but they mix filled and stroke styles |
| `build_runner`, `drift_dev`, `riverpod_generator`, `freezed`, `json_serializable` | dev | Codegen |
| `riverpod_lint` (+ `custom_lint` if required by its version) | dev | Provider lint rules |
| `very_good_analysis` | dev | Lints |
| `mocktail` | dev | Fakes in tests |

No golden or integration test packages yet. They are not needed for spec 000's ACs.

## Test plan

Test helpers:
- `test/helpers/test_database.dart`: `AppDatabase createTestDatabase()` (in-memory).
- `test/helpers/pump_app.dart`: `pumpHabloomApp(tester, {Locale? deviceLocale, DateTime? now})`. It overrides `appDatabaseProvider` with the in-memory DB, `clockProvider` with a `FixedClock`, and sets `tester.platformDispatcher.localesTestValue`.

| AC | Test type | Test file / check |
|---|---|---|
| AC1 (three tabs, state kept) | widget + manual | `test/app/home_shell_test.dart`: the bar shows 3 destinations. Tapping each shows its screen. After Hoje → Agenda, the `TodayScreen` element is still in the tree (`skipOffstage: false`) with the same `State` instance, and going back to Hoje keeps the branch location. Manual: `flutter run` on an Android emulator during `/verify` |
| AC2 (pt / en / other → pt) | unit + widget | `test/app/locale_resolution_test.dart`: `pt_BR`, `pt_PT`, `en_US`, `en_GB`, `fr_FR`, `es`, `null`. `test/app/app_localization_test.dart`: pumps with device `pt_BR`, `en_US` and `de_DE` and finds "Hoje/Agenda/Métricas" vs "Today/Agenda/Metrics" |
| AC3 (fonts, background) | unit + widget + manual | `test/app/theme/app_theme_test.dart`: `scaffoldBackgroundColor == AppColors.background` (`0xFFFBF7F0`), display/headline/title families = `BricolageGrotesque`, body/label = `DMSans`, `HabloomColors` extension present. `test/app/home_shell_test.dart`: the rendered screen title `Text` resolves to `BricolageGrotesque`, and the `Scaffold` background is the token. Manual visual check on the emulator (tests render with the Ahem font) |
| AC4 (format, analyze, test locally + CI) | CI + local commands | `.github/workflows/ci.yml` green on the spec branch PR. `/verify` runs `dart format --set-exit-if-changed .`, `flutter analyze` and `flutter test` locally and pastes the output |
| AC5 (LocalDate) | unit | `test/core/time/local_date_test.dart` (table-driven): `plusDays`/`minusDays` across Jan 31→Feb 1, Feb 28→Mar 1 (2025), Feb 28→29→Mar 1 (2024), Dec 31→Jan 1, `daysUntil` across years, leap rules (1900 no, 2000 yes, 2024 yes, 2100 no), invalid dates (2025-02-29, month 13) rejected, `parse`/`toIsoString` round-trip with zero padding, `weekday` for known dates (2026-10-15 = Thursday = 4, 2024-02-29 = Thursday, 2000-01-01 = Saturday), ordering/equality/hashCode, `fromDateTime` ignores time-of-day and is DST-safe |
| AC6 (boot with in-memory DB + fixed clock) | widget | `test/app/app_test.dart`: `pumpHabloomApp` with in-memory DB and `FixedClock`, `pumpAndSettle`, finds the three tab labels and `TodayScreen`. Asserts the overridden DB and clock providers are the ones in use |
| AC7 (CI fails on ARB key mismatch) | unit + CI | `test/tool/check_arb_parity_test.dart`: `arbKeyDiff` returns an empty diff for equal keys, reports missing-in-en and missing-in-pt, and ignores `@`/`@@locale` metadata and nested placeholder keys. One more test runs it on the real `lib/l10n` files and expects no diff. CI step `dart run tool/check_arb_parity.dart` exits non-zero on mismatch (checked once during `/verify` with a temporary extra key) |

Supporting tests (not tied to an AC):
- `test/core/time/clock_test.dart`: `FixedClock.today()` and the `SystemClock` contract.
- `test/core/ids/id_generator_test.dart`: UUID format, version nibble `7`, uniqueness over 1000 ids, ids generated later sort after earlier ones.
- `test/core/db/app_database_test.dart`: opens in memory, `schemaVersion == 1`, `validateDatabaseSchema()`.

## Risks and mitigations

- **`flutter create .` in a non-empty repo** may touch `.gitignore`/README. Mitigation: run it on a clean tree, review `git diff`, and restore the project's own files.
- **No JDK on the local PATH** (`java` not found), which blocks `flutter build apk` and `flutter run` locally. Mitigation: point Flutter at Android Studio's bundled JBR (`flutter config --jdk-dir`) and confirm with `flutter doctor` before the Android tasks. CI uses `actions/setup-java`.
- **Native SQLite for host tests** (Windows dev machine). `NativeDatabase.memory()` needs a SQLite library on the host. Recent `sqlite3` versions bundle it through build hooks. If they don't, add the documented `sqlite3` setup for tests and note it in the README. Ubuntu CI has libsqlite3.
- **riverpod_lint integration** changed across major versions (custom_lint vs analyzer plugin). Mitigation: follow the installed version's README. If it uses custom_lint, add a separate CI step, because `flutter analyze` does not run custom_lint.
- **Lucide icon names** change between releases. Mitigation: pick names at implementation (for example `sun`/`house`, `calendarDays`, `chartColumn`) and verify them in the widget test by finding the `Icon`.
- **Committed generated code** can go stale. Mitigation: the CI staleness check (`build_runner` + `gen-l10n`, then `git diff --exit-code`).
- **Auto Backup path** depends on drift_flutter's default directory. Mitigation: confirm the on-device DB path once on the emulator (`adb shell run-as app.habloom.habloom ls`) and adjust the backup rules if it differs.
