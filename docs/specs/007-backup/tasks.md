# 007. Backup: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/007-backup`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. One deviation: the ARB keys (T14) come before the application and presentation layers, because no widget may use a string literal (AGENTS.md rule 9). The l10n task near the end (T28) is the en-US check. There are no goldens (the screen adds no visual tokens; it reuses theme cards). The accessibility tests and the manual device check (T29) take their place. T29 also covers what no host test can prove: the real Storage Access Framework picker, Drive, and an Auto Backup restore.

Default test clock: 2026-11-03 09:00 local (Tuesday) → file name `habloom-backup-2026-11-03.json`, date text "3 de nov. de 2026" / "Nov 3, 2026". Default sample document (`test/helpers/backup_fixtures.dart`): 3 active habits + 1 archived + 1 deleted (4 non-deleted, as the spec counts them), 120 live check-ins + 2 soft-deleted.

## Domain (pure Dart, test first)

- [x] T1. Backup records, document and fixtures (AC3, value part)
  - Do: write `test/features/backup/domain/backup_records_test.dart` first: `BackupHabit` / `BackupCheckIn` hold every column (`id`, `createdAt`, `updatedAt`, `deletedAt`, all habit fields incl. `archivedAt`, `reminderTime`, raw `iconKey` string; `habitId`, `date`, `completedAt`); `isDeleted` follows `deletedAt`; `==` / `copyWith`. `BackupDocument`: `formatId == 'habloom-backup'`, `currentVersion == 1`; `liveHabitCount` / `liveCheckInCount` exclude tombstones (archived counts as non-deleted: sample → 4 habits, 120 check-ins); `fileNameFor(LocalDate(2026, 11, 3)) == 'habloom-backup-2026-11-03.json'`. Implement `lib/features/backup/domain/backup_records.dart` and `backup_document.dart` (freezed). Add `test/helpers/backup_fixtures.dart` (builders + sample document). Run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test test/features/backup/domain/backup_records_test.dart` passes.

- [x] T2. `BackupCodec.encode` and round trip (AC3)
  - Do: write `test/features/backup/domain/backup_codec_test.dart` first (table): active, archived, deleted habits, with and without `reminderTime`, unknown icon key; live and deleted check-ins → decoded JSON has `format: "habloom-backup"`, `version: 1`, `exportedAt` ISO-8601 UTC with milliseconds and `Z`, `settings: {}`, every field of every row with the exact key names of plan › Export format v1 (`startDate` / `date` as `yyyy-MM-dd`, `reminderTime` as `HH:mm` or `null`); output is indented; empty document → empty lists; `parse(encode(doc))` yields `BackupParsed(doc)` (equal records). Add `lib/features/backup/domain/backup_parse_result.dart` (sealed `BackupParseResult`, `BackupParseError`) and implement `encode` plus the happy path of `parse` in `backup_codec.dart` (`dart:convert` only).
  - Verify: `flutter test test/features/backup/domain/backup_codec_test.dart` passes.

- [x] T3. `BackupCodec.parse`: envelope errors (AC5, envelope part)
  - Do: extend `backup_codec_test.dart` first (table): `''`, `'not json'`, `'[]'`, `'42'`, `{}` without `format`, `format: "other"` → `notABackup`; `version: 2` → `newerVersion`; `version: 0`, `-1`, `"1"`, `1.5`, missing → `corrupt`; `habits` / `checkIns` missing or not a list → `corrupt`; valid v1 with empty lists → parsed; `settings` missing, `{}` or `{"x": 1}` → parsed and ignored; unknown top-level and row fields → parsed.
  - Verify: `flutter test test/features/backup/domain/backup_codec_test.dart` passes.

- [x] T4. `BackupCodec.parse`: record validation (AC5, record part)
  - Do: extend `backup_codec_test.dart` first, one row per rule in plan › Validation, each → `corrupt`: missing / empty / duplicate habit `id`, duplicate check-in `id`; instant without zone, not a string, unparsable; `name` empty, > 60 chars or invalid per `HabitName`; empty `iconKey`; `scheduleType` other than `daily` / `weekdays`; `weekdaysMask` 0, 128, or `daily` with ≠ 127, `weekdays` with 127 (plan: `daily` ⇔ 127); bad `startDate` / `date`; `sortOrder` negative or `1.5`; `reminderTime` `'7:30'`, `'24:00'`; two live check-ins for one (habit, date) in the file (a live + a deleted one is fine); wrong JSON type on any field. Implement the validators in `backup_codec.dart`, reusing `HabitName`, `LocalDate.parse`, `LocalTime.parse` and the schedule rules from the habits domain.
  - Verify: `flutter test test/features/backup/domain/backup_codec_test.dart` passes.

- [x] T5. `danglingCheckIns` (AC5, AC6, reference part)
  - Do: extend `backup_codec_test.dart` first (table): check-in whose habit is in the file → none; habit only in the local id set → none; habit deleted locally (id still in the set) → none; habit nowhere → returned; a soft-deleted check-in pointing nowhere → also returned (it would break the FK). Implement `danglingCheckIns(document, Set<String> localHabitIds)` in `backup_codec.dart`.
  - Verify: `flutter test test/features/backup/domain/backup_codec_test.dart` passes.

- [x] T6. `planMerge`: last write wins (AC8)
  - Do: write `test/features/backup/domain/backup_merge_test.dart` first (table, for habits and for check-ins): unknown id → insert, counted; file `updatedAt` newer → replace, counted; older → keep, not written; equal → keep (tie keeps local); newer tombstone → written with the file's `deletedAt` (soft delete); newer live row over a local tombstone → restore; a local row absent from the file → untouched; for every case, every local id is still in the merged result (never dropped); `isEmpty` when nothing is written. Implement `lib/features/backup/domain/backup_merge.dart` (`BackupSnapshot`, `BackupMergePlan`, `planMerge({local, incoming, now})`) without collisions and ordering yet.
  - Verify: `flutter test test/features/backup/domain/backup_merge_test.dart` passes.

- [x] T7. `planMerge`: collisions, order and idempotence (AC9, AC12)
  - Do: extend `backup_merge_test.dart` first: two live check-ins for one (habit, date) with different ids → newer `updatedAt` stays live, tie keeps the local row, the loser is written with `deletedAt = updatedAt = now`, a local loser counts in `checkInsChanged`; `checkInWrites` lists deleted-final rows before live ones; habit order with gaps, duplicates and imported habits → non-deleted habits renumbered `0..n-1` by (`sortOrder`, `createdAt`, `id`), only habits whose `sortOrder` changes are written (with `updatedAt = now`) and renumbering alone does not count; deleted habits keep their `sortOrder`. Idempotence: merging a document into the result of merging it → empty plan; merging a snapshot's own export → empty plan; merging into an empty snapshot → every file row inserted, no renumbering for a consistent file.
  - Verify: `flutter test test/features/backup/domain/backup_merge_test.dart` passes.

- [x] T8. `BackupStore`, `BackupFiles` and `FakeBackupFiles`
  - Do: add `lib/features/backup/domain/backup_store.dart` (`snapshot()`, `habitIds()`, `merge(document, now) → BackupMergePlan`) and `backup_files.dart` (`save(fileName, bytes) → bool`, `pick() → List<int>?`). Add `test/helpers/fake_backup_files.dart` (records saved name and bytes, scripted pick bytes, cancel → `false` / `null`, throw, `Completer`-driven delay) and `test/helpers/fake_backup_files_test.dart` for the fake's own behaviour.
  - Verify: `flutter test test/helpers/fake_backup_files_test.dart test/features/backup/domain/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod|file_picker)|/data/|/application/|/presentation/" lib/features/backup/domain` finds nothing.

## Data

- [x] T9. `app_settings` table, schema v5 and migration (AC15, schema part)
  - Do: add `lib/core/settings/app_settings_table.dart` (`AppSettings`, row `AppSettingRow`; `id`, `createdAt`, `updatedAt`, `deletedAt` with `UtcMillisConverter`, `key` unique, `value`); register it in `lib/core/db/app_database.dart`, `schemaVersion` 5, `from4To5` creating the table. Run `dart run build_runner build -d` and `dart run drift_dev make-migrations` (`drift_schemas/default/drift_schema_v5.json`, regenerated `app_database.steps.dart`, `test/core/db/generated/schema_v5.dart`). Extend `test/core/db/migration_test.dart`: v1…v4 → v5 `migrateAndValidate`; a v4 habit with a reminder and its check-ins survive unchanged; `app_settings` is empty after the upgrade; the "opened by the vN app" tests target v5.
  - Verify: `flutter test test/core/db/` passes; `git status` shows the v5 schema JSON and generated files.

- [x] T10. `AppSettingsDao`, `AppSettingsStore` and provider (AC15, AC2, storage part)
  - Do: write `test/core/settings/app_settings_store_test.dart` first (in-memory DB, `FakeClock`, fixed ids): unknown key → `null`; `write` then read → value; overwrite keeps `id` and `createdAt`, bumps `updatedAt`, still one row; `watch(key)` emits `null`, then the value, then the new value; keys are independent. Implement `lib/core/settings/app_settings_dao.dart` (`watchValue`, `getValue`, `upsert`), `app_settings_store.dart` and `app_settings_providers.dart` (`appSettingsStoreProvider`, keepAlive). Run build_runner.
  - Verify: `flutter test test/core/settings/` passes.

- [x] T11. Row mapper and `DriftBackupStore` reads (AC3, data part)
  - Do: write `test/features/backup/data/backup_row_mapper_test.dart` and `drift_backup_store_test.dart` first (in-memory DB): `HabitRow` ↔ `BackupHabit` and `CheckInRow` ↔ `BackupCheckIn` round-trip every column (unknown icon key kept as a string, `reminderTime` `null` and 07:30); `snapshot()` returns active, archived and soft-deleted habits and live and soft-deleted check-ins; `habitIds()` includes soft-deleted habits. Implement `lib/features/backup/data/backup_row_mapper.dart` and the read side of `drift_backup_store.dart` (snapshot in one transaction; imports `core/db` only).
  - Verify: `flutter test test/features/backup/data/` passes; `rg "features/(habits|checkins)/data" lib/features/backup` finds nothing.

- [x] T12. `DriftBackupStore.merge` in one transaction (AC8, AC9, AC13, data part)
  - Do: extend `drift_backup_store_test.dart` first: merge of the sample into an empty DB → every row present, equal to the file; merge into a seeded DB → row count never decreases and every local id still present; a file live check-in colliding with a local live one for the same (habit, date) does not trip the partial unique index and leaves exactly one live row; resulting habit order is `0..n-1`; a check-in for a habit only in the file is written after its habit (FK); returned plan counts match the rows written; AC13: a test-only SQLite trigger `RAISE(ABORT)` on one check-in insert → `merge` throws and every table equals its state before. Implement `merge` (read snapshot → `planMerge` → habits, then deleted-final check-ins, then live ones, `insertOnConflictUpdate`, inside `db.transaction`).
  - Verify: `flutter test test/features/backup/data/drift_backup_store_test.dart` passes.

- [x] T13. `file_picker` and `FilePickerBackupFiles` (AC4, gateway part)
  - Do: `flutter pub add file_picker` (latest stable, caret range). Write `test/features/backup/data/file_picker_backup_files_test.dart` first with a fake `FilePicker.platform`: `save` calls `saveFile(fileName: 'habloom-backup-2026-11-03.json', bytes: …)` and returns `true` for a path, `false` for `null` (cancel); `pick` calls `pickFiles(type: FileType.any, withData: true)`, returns `bytes` when present, reads the file at `path` when bytes are missing, returns `null` on cancel; exceptions propagate. Implement `lib/features/backup/data/file_picker_backup_files.dart`.
  - Verify: `flutter test test/features/backup/data/file_picker_backup_files_test.dart` passes; `flutter build apk --debug` exits 0.

## Strings (before application and presentation)

- [x] T14. ARB keys (AC16, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: `backupLastExport('3 de nov. de 2026')`; `backupHabitCount(1)` → "1 hábito" / "1 habit", `(4)` → "4 hábitos"; `backupCheckInCount(120)`; `backupImportConfirmBody` and `backupImportSuccess` with the count strings, in pt and en. Add every key from plan › l10n keys to `lib/l10n/app_pt.arb` (with `@key` descriptions, typed placeholders) and `app_en.arb`. Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Application

- [x] T15. Backup providers and default test overrides (AC2, provider part)
  - Do: write `test/features/backup/application/backup_providers_test.dart` first: `lastExportProvider` is `null` with no setting, decodes `"2026-11-03T12:00:00.000Z"` to that UTC instant, is `null` for a malformed value, and emits again after a write. Implement `lib/features/backup/application/backup_providers.dart` (`backupStoreProvider`, `backupFilesProvider`, `lastExportProvider`). Add `FakeBackupFiles` to the default overrides in `test/helpers/pump_app.dart` and `provider_helpers.dart`. Run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test` passes (whole suite, no `MissingPluginException`).

- [x] T16. `BackupController.export` (AC2, AC4, AC17, export part)
  - Do: write `test/features/backup/application/backup_controller_test.dart` first (in-memory DB, `FakeClock` 2026-11-03 09:00, `FakeBackupFiles`): export → fake receives `habloom-backup-2026-11-03.json` and bytes that parse to the DB's full snapshot with `exportedAt == clock.now().toUtc()`; outcome `saved`; `lastExportProvider` is that instant; cancel → `cancelled`, last export unchanged; gateway throws → `failed`, unchanged; state is `exporting` while the fake's completer is pending, a second `export()` / `prepareImport()` then returns at once without acting, state is `idle` after success, cancel and failure. AC2 restart: with a file DB in a temp dir, export, dispose the container, open a new one on the same file → `lastExportProvider` still 2026-11-03. Implement `lib/features/backup/application/backup_controller.dart` (`BackupBusy`, `ExportOutcome`, `export()`); run build_runner.
  - Verify: `flutter test test/features/backup/application/backup_controller_test.dart` passes.

- [x] T17. `prepareImport` and `cancelImport` (AC6, AC7, application part)
  - Do: extend `backup_controller_test.dart` first (table): pick cancelled → `cancelled`, `idle`; a gateway exception → `unreadable`; non-UTF-8 bytes (an image: not JSON, per the spec and T29) / not a backup → `rejected(notABackup)`; newer version / corrupt / dangling check-in → `rejected` with the matching error and `idle`; for each, DB rows identical before and after; a valid sample → `ready` with `exportedAt`, 4 habits and 120 check-ins (tombstones excluded), state stays `importing`, nothing written; `cancelImport()` → `idle`, DB unchanged. Implement `prepareImport` (pick → `utf8.decode` → `BackupCodec.parse` → `danglingCheckIns` against `BackupStore.habitIds()`) and `cancelImport`.
  - Verify: `flutter test test/features/backup/application/backup_controller_test.dart` passes.

- [x] T18. `confirmImport` (AC12, AC13, application part)
  - Do: extend `backup_controller_test.dart` first: `confirmImport(doc)` on an empty DB → `merged(5, 122)` (every file row inserted, tombstones included) and `idle`; importing the same file again → `merged(0, 0)`, rows unchanged (AC12); exporting then importing the export back → `merged(0, 0)`; a `BackupStore` fake that throws → `ImportOutcome.failed`, `idle` (AC13); merge `now` comes from `clockProvider`. Implement `confirmImport` (reset to `idle` in `finally`).
  - Verify: `flutter test test/features/backup/application/backup_controller_test.dart` passes.

- [x] T19. Large backup benchmark (plan › Risks, large files)
  - Do: write `test/features/backup/application/backup_benchmark_test.dart`: build a 5-year fixture (20 habits × 1800 days ≈ 36 000 check-ins), time `BackupCodec.parse` + `planMerge` against an empty and a full snapshot, print the times, and assert the result is correct (counts). If the median exceeds ~16 ms on the dev machine, move parse and plan into `Isolate.run` in `BackupController` and keep the test asserting correctness only; otherwise leave the controller unchanged and note the measured numbers in `plan.md`.
  - Verify: `flutter test test/features/backup/application/backup_benchmark_test.dart` passes; the decision and numbers are recorded in `plan.md`.

- [x] T20. Import flow updates derived state and reminders (AC10, AC11)
  - Do: write `test/features/backup/application/backup_import_flow_test.dart` first (in-memory DB, `FakeClock`, `FakeReminderScheduler`, one container, no restart): empty DB, keep `todayBoardProvider`, `habitDetailProvider(id)`, `agendaPageProvider`, `metricsBoardProvider` and `reminderSyncProvider` listened, `prepareImport` + `confirmImport` of a fixture with a known streak and garden level → each provider shows the imported habits, check-ins, streak and garden level from the file (AC10); a habit with `reminderTime` 07:30 has its pending reminders exactly as `planReminders` gives (AC11); a deleted habit in the file has none. Fix wiring only if a provider does not react.
  - Verify: `flutter test test/features/backup/application/backup_import_flow_test.dart` passes.

- [x] T21. Auto Backup rules and restore start (AC14, host part)
  - Do: write `test/android/backup_rules_test.dart` first: parse `backup_rules.xml` and `data_extraction_rules.xml`; both include `app_flutter/habloom.sqlite` (cloud backup and device transfer); open the app's connection (or a `NativeDatabase` built with the same options) on a temp file and read `PRAGMA journal_mode`: if `wal`, assert both XML files also include `habloom.sqlite-wal` and `-shm` (and add them); otherwise assert the mode is not WAL. Write `test/features/backup/application/restore_start_test.dart`: a DB file written by one container (habits, check-ins, a reminder) is opened by a fresh container, as after a restore → habits and check-ins present, `ReminderSync` schedules the reminder's pending notifications on start.
  - Verify: `flutter test test/android/ test/features/backup/application/restore_start_test.dart` passes.

## Presentation

- [x] T22. `backupDate` and `BackupInfoCard`
  - Do: write `test/features/backup/presentation/backup_formatting_test.dart` first: `2026-11-03T12:00:00Z` → "3 de nov. de 2026" (pt_BR) / "Nov 3, 2026" (en_US); an instant just after local midnight UTC−3 uses the local date. Write `test/features/backup/presentation/widgets/backup_info_card_test.dart` first: stroke icon, title, body, optional children rendered; only theme tokens. Implement `lib/features/backup/presentation/backup_formatting.dart` and `widgets/backup_info_card.dart`.
  - Verify: `flutter test test/features/backup/presentation/` passes.

- [x] T23. `BackupScreen` layout and last export (AC1, AC2, screen part)
  - Do: write `test/features/backup/presentation/backup_screen_test.dart` first: AppBar "Backup e dados"; card "Backup automático" (cloud icon) with its body; card "Backup manual" (file icon) with its body, "Exportar dados" (primary) and "Importar dados" (secondary); no export → "Você ainda não exportou seus dados."; with `backup.lastExportAt` set → "Último backup: 3 de nov. de 2026". Implement `lib/features/backup/presentation/backup_screen.dart` (layout only, buttons wired to no-ops for now).
  - Verify: `flutter test test/features/backup/presentation/backup_screen_test.dart` passes.

- [x] T24. Export from the screen (AC2, AC4, AC17)
  - Do: extend `backup_screen_test.dart` first: tap "Exportar dados" → `FakeBackupFiles` got `habloom-backup-2026-11-03.json`, snackbar "Backup exportado.", line becomes "Último backup: 3 de nov. de 2026"; cancel → no snackbar, line unchanged; gateway throws → "Não foi possível exportar. Tente de novo.", line unchanged; while the fake is pending both buttons are disabled, the export button shows progress ("Exportando dados" semantics), a second tap does nothing. Wire export in `backup_screen.dart`.
  - Verify: `flutter test test/features/backup/presentation/backup_screen_test.dart` passes.

- [x] T25. Import from the screen (AC6, AC7, AC12, AC13, AC17)
  - Do: extend `backup_screen_test.dart` first: invalid files → "Esse arquivo não é um backup do Habloom." / "Esse backup foi feito por uma versão mais nova do Habloom. Atualize o app e tente de novo." / "Não foi possível ler esse backup. O arquivo pode estar corrompido.", no dialog, DB unchanged (AC6); unreadable → "Não foi possível importar. Tente de novo."; valid sample → dialog "Importar backup?" with "Backup de 3 de nov. de 2026 com 4 hábitos e 120 check-ins. Os dados serão mesclados…", buttons disabled behind it; "Cancelar", back or tap outside → DB unchanged, buttons enabled (AC7); "Importar" → "Backup importado: … hábitos e … check-ins atualizados."; importing again → "Seus dados já estavam atualizados." (AC12); a throwing store → "Não foi possível importar. Tente de novo." (AC13). Wire import and the dialog in `backup_screen.dart`.
  - Verify: `flutter test test/features/backup/presentation/backup_screen_test.dart` passes.

- [x] T26. Route and Today header entry point (AC1)
  - Do: extend `test/features/habits/presentation/widgets/today_header_test.dart` first: a settings stroke icon button with tooltip / label "Backup e dados", 48 dp; tap → `/today/backup` opens `BackupScreen` over the bottom bar; back → Today. Extend `test/app/router_test.dart` (or the existing router test) for `AppRoutes.backup` on the root navigator, declared before `habits/...`. Implement in `lib/app/router.dart` and `lib/features/habits/presentation/widgets/today_header.dart` (`LucideIcons.settings`).
  - Verify: `flutter test test/features/habits/presentation/ test/app/` passes.

- [x] T27. Accessibility (AC17)
  - Do: write `test/features/backup/presentation/backup_accessibility_test.dart` first at 412 dp and 360 dp: Today header icon labelled "Backup e dados"; buttons labelled "Exportar dados" / "Importar dados"; `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`; no overflow at 360 dp and with text scale 1.3; during export and during import (fake pending) both buttons are disabled and expose progress. Fix widgets if any check fails.
  - Verify: `flutter test test/features/backup/presentation/backup_accessibility_test.dart` passes.

## l10n

- [x] T28. en-US copy (AC16)
  - Do: add en-US smoke tests (device locale `en_US`) to `backup_screen_test.dart`: "Backup and data", "Automatic backup", "You haven't exported your data yet.", "Last backup: Nov 3, 2026", dialog "Import backup?" with "Backup from Nov 3, 2026 with 4 habits and 120 check-ins…", "1 habit" / "1 check-in" singulars, "Your data was already up to date.". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/backup/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/core/widgets` finds no string literals; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart' --glob '!**/domain/**'` finds nothing; `rg "DateTime\.now\(\)" lib --glob '!lib/core/time/**'` finds nothing.

## Manual check (in place of goldens / integration)

- [x] T29. Device check (AC4, AC10, AC14, AC17)
  - Do: on an Android 13+ emulator or device (`flutter run --release`): Today → settings icon → "Backup e dados"; export to local Downloads and to Google Drive → the suggested name is `habloom-backup-<today>.json`, the file opens as indented JSON, "Último backup" updates and survives an app restart; cancel the picker → no message (AC4); import a renamed `.txt` / an image → "Esse arquivo não é um backup do Habloom."; clear app data, import the Drive file → Today, Habit detail, Agenda and Metrics show the data without a restart and reminders fire (AC10); Auto Backup: `adb shell bmgr enable true`, `adb shell bmgr backupnow app.habloom.habloom`, uninstall, reinstall (or `adb shell bmgr restore`) → habits, check-ins and the last export date are back and reminders are pending (AC14); TalkBack reads the header icon and both buttons, and announces progress (AC17); no emoji.
  - Verify: findings noted in the PR description, and any fixes made with tests.

## Docs and final

- [x] T30. Docs
  - Do: `docs/architecture/data-model.md`: `app_settings` columns and schema v5, the full export format v1, validation rules, merge rules (last write wins, tie keeps local, collisions, order renumbering), clock-skew note, `backup.lastExportAt` not exported. `docs/architecture/overview.md`: `backup/` layers, `core/settings/`, why `DriftBackupStore` reads `core/db` tables directly (plan › Placement note). `docs/architecture/tech-stack.md`: backup row → `file_picker` (installed version) only; `path_provider` / `share_plus` not used. `docs/specs/README.md`: spec 007 status → In progress. Update `plan.md` where the implementation deviated (WAL outcome of T21, benchmark outcome of T19).
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T31. Final: run `/verify 007`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and `flutter build apk --release`, and paste the output. Walk through AC1–AC17 against the tests above and the T29 device check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 007` report with real command outputs; every AC ticked.
