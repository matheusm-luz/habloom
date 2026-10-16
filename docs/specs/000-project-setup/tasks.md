# 000. Project setup: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/000-project-setup`.

Order note: this spec builds the foundation, so scaffolding (T1–T2) comes before the usual domain → data → application → presentation order. Feature-level domain/data/application layers do not exist yet. Their stand-ins here are `core/time`, `core/ids` and `core/db`. Spec 000 has no golden or integration tests (see the plan's test plan); their place in the order is taken by the manual emulator checks in T15.

- [x] T1. Scaffold the Flutter project
  - Do: on a clean tree, run `flutter create --org app.habloom --project-name habloom --platforms android,ios .`. Review `git diff` and restore the project's own `README.md` and `.gitignore`, merging in the new Flutter/Android/iOS ignore entries. Delete the counter app (`lib/main.dart` body, `test/widget_test.dart`) and leave a minimal `main.dart` that runs an empty `MaterialApp`. Add `.fvmrc` with `{"flutter": "3.47.7"}`. Check `applicationId = "app.habloom.habloom"` in `android/app/build.gradle.kts`.
  - Verify: `flutter pub get` succeeds; `flutter analyze` reports 0 issues; `git status` shows no changes to `AGENTS.md`, `CLAUDE.md`, `docs/` or `.github/`.

- [x] T2. Add dependencies, lints and codegen config
  - Do: `flutter pub add` the runtime and dev packages listed in plan.md "New dependencies" (`sqlite3_flutter_libs` / `custom_lint` only if the resolved versions require them). Set `flutter: generate: true`. Write `analysis_options.yaml` (very_good_analysis, generated-file excludes, riverpod_lint wired the way its installed version documents, `public_member_api_docs: false`). Write `build.yaml` with the drift options (`databases`, `schema_dir: drift_schemas/`, `test_dir: test/core/db/generated/`). Commit `pubspec.lock`.
  - Verify: `dart run build_runner build -d` exits 0; `flutter analyze` reports 0 issues; `dart run custom_lint` exits 0 (if custom_lint is used).

- [x] T3. `LocalDate` value object (test first, AC5)
  - Do: write `test/core/time/local_date_test.dart` first, with the table-driven cases from plan.md AC5 (month/year boundaries, 2024/2025 February, leap rules 1900/2000/2024/2100, invalid dates, parse/format round-trip, ISO weekday for known dates, ordering/equality/hashCode, `fromDateTime` ignoring time of day). Watch it fail. Then implement `lib/core/time/local_date.dart` in pure Dart, with arithmetic through `DateTime.utc`.
  - Verify: `flutter test test/core/time/local_date_test.dart` passes; `local_date.dart` imports nothing outside `dart:*` and `package:meta` (pure Dart, for `@immutable`).

- [x] T4. `Clock` and `clockProvider`
  - Do: write `test/core/time/clock_test.dart` first (`FixedClock.now()`, `FixedClock.today()` returns the right `LocalDate` including near midnight, `SystemClock` returns a non-null `DateTime`). Implement `lib/core/time/clock.dart` (pure Dart: `Clock`, `SystemClock`, `FixedClock`, `today()` extension) and `lib/core/time/clock_provider.dart` (`@Riverpod(keepAlive: true)`). Run build_runner.
  - Verify: `flutter test test/core/time/` passes; `rg "DateTime.now\(" lib` matches only `lib/core/time/clock.dart`.

- [x] T5. UUIDv7 `IdGenerator` and `idGeneratorProvider`
  - Do: write `test/core/ids/id_generator_test.dart` first (UUID format regex, version nibble `7`, 1000 unique ids, later ids sort after earlier ones). Implement `lib/core/ids/id_generator.dart` (pure Dart, `UuidV7IdGenerator` over `uuid`) and `lib/core/ids/id_generator_provider.dart`. Run build_runner.
  - Verify: `flutter test test/core/ids/` passes.

- [x] T6. Empty `AppDatabase` (schema v1), provider and test helper
  - Do: write `test/core/db/app_database_test.dart` first (opens in memory, `schemaVersion == 1`, `validateDatabaseSchema()` passes). Implement `lib/core/db/app_database.dart` (`@DriftDatabase()`, `AppDatabase(QueryExecutor)`, `schemaVersion => 1`, default `MigrationStrategy`), `lib/core/db/connection.dart` (`driftDatabase(name: 'habloom')`) and `lib/core/db/app_database_provider.dart` (keepAlive, `ref.onDispose(db.close)`). Add `test/helpers/test_database.dart` (`createTestDatabase()`). Run build_runner, then `dart run drift_dev make-migrations` to create `drift_schemas/default/drift_schema_v1.json` and `test/core/db/generated/`.
  - Verify: `flutter test test/core/db/` passes on this Windows machine (if native SQLite is missing, apply the test setup from the plan's risk list and document it in the README); the schema dump file exists and is committed.

- [x] T7. l10n setup and locale resolution (AC2, unit part)
  - Do: add `l10n.yaml` (as in plan.md). Create `lib/l10n/app_pt.arb` (template, with `@key` descriptions) and `lib/l10n/app_en.arb` with the 5 keys from plan.md. Run `flutter gen-l10n`. Write `test/app/locale_resolution_test.dart` first (`pt_BR`, `pt_PT` → pt; `en_US`, `en_GB` → en; `fr_FR`, `es`, `null` → pt), then implement `lib/app/locale_resolution.dart`.
  - Verify: `flutter gen-l10n` exits 0 and writes `lib/l10n/gen/`; `flutter test test/app/locale_resolution_test.dart` passes.

- [x] T8. ARB key parity tool (AC7)
  - Do: write `test/tool/check_arb_parity_test.dart` first (equal keys → empty diff; key missing in en or in pt is reported; `@key`, `@@locale` and nested `placeholders` keys are ignored; the real `lib/l10n` files have no diff). Implement `tool/check_arb_parity.dart` (`arbKeyDiff` + `main()` that prints the diff and exits 1 on mismatch).
  - Verify: `flutter test test/tool/` passes; `dart run tool/check_arb_parity.dart` exits 0; adding a temporary key only to `app_pt.arb` makes it exit 1 (then revert).

- [x] T9. Theme tokens and bundled fonts (AC3, unit part)
  - Do: add the static TTFs (Regular/Medium/SemiBold/Bold) for Bricolage Grotesque and DM Sans plus `OFL.txt` to `assets/fonts/`, and declare the `BricolageGrotesque` and `DMSans` families in `pubspec.yaml`. Write `test/app/theme/app_theme_test.dart` first (background `0xFFFBF7F0`, font families per text role, `HabloomColors` extension present with all 8 tokens, `lerp`/`copyWith` behave). Implement `app_colors.dart`, `habloom_colors.dart`, `app_typography.dart`, `app_spacing.dart` and `app_theme.dart` under `lib/app/theme/`.
  - Verify: `flutter test test/app/theme/` passes; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart'` finds nothing.

- [x] T10. App, router, shell and placeholder screens (AC6)
  - Do: implement `lib/core/widgets/placeholder_view.dart`; `TodayScreen`, `AgendaScreen` and `MetricsScreen` under their feature `presentation/` folders; `lib/app/router.dart` (`routerProvider`, `StatefulShellRoute.indexedStack`, `/today` `/agenda` `/metrics`); `lib/app/home_shell.dart` (`NavigationBar` with Lucide stroke icons and l10n labels); `lib/app/app.dart` (`HabloomApp`: `MaterialApp.router`, theme, localization delegates, `localeResolutionCallback: resolveAppLocale`, and an eager `ref.watch(appDatabaseProvider)` so the DB opens at startup); `lib/main.dart` (`ProviderScope`). Add `test/helpers/pump_app.dart` (`pumpHabloomApp` with in-memory DB, `FixedClock`, device locale). Write `test/app/app_test.dart` (boots, finds the three tab labels and `TodayScreen`, and confirms the overridden DB and clock are the instances in use).
  - Verify: `dart run build_runner build -d` exits 0; `flutter test test/app/app_test.dart` passes.

- [x] T11. Shell behaviour and localization widget tests (AC1, AC2, AC3)
  - Do: write `test/app/home_shell_test.dart`: 3 destinations with stroke `Icon`s; tapping each tab shows its screen; after Hoje → Agenda the `TodayScreen` stays in the tree (`skipOffstage: false`) with the same `State`; going back to Hoje keeps the branch; the screen title `Text` resolves to `BricolageGrotesque`; the `Scaffold` background is the `background` token. Write `test/app/app_localization_test.dart`: device `pt_BR` → "Hoje/Agenda/Métricas", `en_US` → "Today/Agenda/Metrics", `de_DE` → pt-BR labels. Fix any code these tests expose.
  - Verify: `flutter test test/app/` passes.

- [x] T12. Android configuration
  - Do: in `android/app/build.gradle.kts` set `minSdk = 24`. In `AndroidManifest.xml` set `android:label="Habloom"`, `android:allowBackup="true"`, `android:fullBackupContent="@xml/backup_rules"` and `android:dataExtractionRules="@xml/data_extraction_rules"`. Add `res/xml/backup_rules.xml` and `res/xml/data_extraction_rules.xml` that include `root` domain `app_flutter/habloom.sqlite` (Flutter's documents dir is `/data/data/<pkg>/app_flutter`, not under `files/`).
  - Verify: `flutter doctor -v` shows a working Android toolchain with a supported JDK; `flutter build apk --debug` succeeds.

- [x] T13. CI workflow
  - Do: update `.github/workflows/ci.yml`: remove the "project exists" guard; `actions/setup-java` (temurin 17); `subosito/flutter-action` with `flutter-version-file: .fvmrc`; `flutter pub get`; `dart run build_runner build -d` + `flutter gen-l10n`, then `git diff --exit-code` (stale generated code fails); `dart run tool/check_arb_parity.dart` in place of the grep step; `dart run custom_lint` if used; format check; analyze; `flutter test --coverage`; `flutter build apk --debug`.
  - Verify: the workflow YAML is valid (`actionlint` if available, otherwise review); after the user approves pushing the branch, the CI run on `spec/000-project-setup` is green (`gh run watch`).

- [x] T14. Docs
  - Do: README gets the Flutter version, the setup and codegen commands, the JDK note and the generated-code policy. `docs/architecture/tech-stack.md` records Flutter 3.47.7, the committed-generated-code policy and the riverpod_lint integration actually used. `docs/specs/README.md`: spec 000 index status → In progress. Update `plan.md` if implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T15. Final: run `/verify 000`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate locally and paste the output (AC4). On an Android emulator: `flutter run`; check the three tabs and that tab state is kept (AC1); switch the device language between Portuguese, English and another language (AC2); visually check the fonts and the `#FBF7F0` background (AC3); `adb shell run-as app.habloom.habloom ls app_flutter` shows `habloom.sqlite`, matching the backup rules. Confirm the CI run is green (AC4) and the AC7 negative check from T8. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 000` report with real command outputs; every AC ticked.
