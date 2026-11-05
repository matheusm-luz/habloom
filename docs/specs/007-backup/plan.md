# 007. Backup: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

A new `features/backup/` feature with all four layers. It works on **full rows** (tombstones included), which the existing `Habit` / `CheckIn` entities and repositories deliberately hide, so it does not extend `HabitRepository` or `CheckInRepository`:

1. **Domain (pure Dart).** `BackupHabit` and `BackupCheckIn` mirror every stored column, `deletedAt` included, with raw values where the app is lenient on read (`iconKey` stays a string, so an unknown key round-trips instead of becoming the default icon). `BackupDocument` holds `exportedAt`, the two lists and the format version. `BackupCodec` encodes it to JSON and parses it back with `dart:convert`, returning a typed `BackupParseResult` (`ok(document)` or one of `notABackup`, `newerVersion`, `corrupt`); every field is validated by hand so each failure maps to its own error (AC5). `planMerge` is a pure function: local snapshot + document + now → `BackupMergePlan` (the rows to write and the counts for the message). It applies last write wins by `updatedAt` per `id`, resolves (habit, date) collisions of live check-ins and renumbers habit order (AC8, AC9).
2. **Data.** `DriftBackupStore` implements the domain `BackupStore` on `AppDatabase` directly (`db.habits`, `db.checkIns`, `db.transaction`). It imports only `core/db`, never another feature's `data/` (rule 4): the row classes `HabitRow` / `CheckInRow` are generated into `core/db/app_database.g.dart`. `merge(document, now)` runs **one transaction**: read the snapshot, call `planMerge`, write habits first (FK), then check-ins whose final state is deleted, then live ones, so the partial unique index never sees two live rows mid-way. Any exception rolls everything back (AC13). Rows are written with `insertOnConflictUpdate`, never deleted. `FilePickerBackupFiles` implements the domain `BackupFiles` gateway with `file_picker`: `saveFile(fileName, bytes)` (Android "save as" via SAF, `null` on cancel) and `pickFiles(withData: true)`.
3. **Application.** `BackupController` (a `Notifier<BackupBusy>`) runs export and import, keeps the "busy" flag that disables the buttons (AC17), and returns typed outcomes the screen turns into snackbars and the confirmation dialog. Import is two steps: `prepareImport()` (pick → decode UTF-8 → parse → check every check-in's habit is in the file or in the database) returns a preview without writing anything, and `confirmImport(document)` merges. The last export instant is stored with the new `core/settings` key/value store.
4. **Presentation.** `BackupScreen` at `/today/backup` on the root navigator (covers the bottom bar), opened by a settings `IconButton` in `TodayHeader`.

Everything derived updates by itself: the merge writes through the same `AppDatabase`, so Drift's `watch` streams behind `habitsProvider` and `checkInsProvider` emit after the commit; Today, Habit detail, Agenda and Metrics rebuild (AC10), and `ReminderSync` (spec 006) reconciles the notifications from the merged habits (AC11). Nothing derived is read from the file.

Merge rules in `planMerge` (all on UTC instants, "newer" means strictly greater `updatedAt`; a tie keeps the local row):

- A file row whose `id` is unknown locally is inserted; a known one replaces the local row only when newer. Tombstones are ordinary rows: a newer deleted row soft-deletes, a newer live row restores.
- **Live check-in collision** (two live rows for one (habit, date) in the merged set, different ids): the newer `updatedAt` stays live (tie: the local row); the other is written with `deletedAt = updatedAt = now`. On a second import the local tombstone is newer than the file's live row, so nothing changes (AC12).
- **Habit order:** non-deleted habits of the merged set, sorted by (`sortOrder`, `createdAt`, `id`), get `0..n-1`; a habit whose `sortOrder` changes is written with `updatedAt = now`, as `saveOrder` does. A file exported from a consistent database is already `0..n-1`, so a same-phone or empty-app import writes no renumbering.
- **Counts** for the message: file habits and file check-ins actually inserted or replaced (tombstones included), plus local check-ins soft-deleted by a collision. Pure renumbering does not count. Both zero → "Seus dados já estavam atualizados."
- The file's own invariants are checked by the parser, not the planner: duplicate ids, or two live check-ins for one (habit, date) inside the file, are `corrupt` (a real export cannot contain them).

Export reads both tables inside one transaction (a consistent snapshot even if the reminder action writes meanwhile), sets `exportedAt = clock.now().toUtc()`, names the file `habloom-backup-${clock.today().toIsoString()}.json`, and writes indented UTF-8 JSON. Only after the gateway reports `saved` is `backup.lastExportAt` stored (AC2, AC4). Cancel → `ExportOutcome.cancelled`, no message; an exception → `ExportOutcome.failed`, the date is unchanged.

Auto Backup is already configured (spec 000: `backup_rules.xml`, `data_extraction_rules.xml` include `app_flutter/habloom.sqlite`). `app_settings` lives in that same file, so the last export date travels with it. The plan adds a config test that keeps the rules and the database's journal mode consistent (see Risks), and relies on spec 006's start-up reconciliation for the reminders after a restore (AC14).

## Data model changes

- **New table `app_settings`** (schema **v5**), the key/value store data-model.md already announces, shaped to follow rule 7:

  | Column | Type | Notes |
  |---|---|---|
  | `id` | TEXT PK | UUIDv7 |
  | `created_at`, `updated_at` | INTEGER | UTC millis, `UtcMillisConverter` |
  | `deleted_at` | INTEGER NULL | soft delete (unused for now) |
  | `key` | TEXT UNIQUE | e.g. `backup.lastExportAt` |
  | `value` | TEXT | JSON-encoded value |

  `backup.lastExportAt` holds the export instant as a JSON string (`"2026-11-03T12:00:00.000Z"`); the screen shows its local date. It is device-local and **not exported** (a backup restored on another phone does not claim that phone exported it).
- `schemaVersion` 4 → **5**; `from4To5: (m, schema) => m.createTable(schema.appSettings)`. `dart run drift_dev make-migrations`: `drift_schemas/default/drift_schema_v5.json`, regenerated `app_database.steps.dart` and `test/core/db/generated/` (`schema_v5.dart`).
- Migration tests: v1…v4 → v5 `migrateAndValidate`; a v4 habit with a reminder and its check-ins survive; `app_settings` is empty after the upgrade; the existing "opened by the vN app" expectations target v5.
- No change to `habits` or `check_ins`.
- **Export format v1** (fixes the sketch in data-model.md):

  ```json
  {
    "format": "habloom-backup",
    "version": 1,
    "exportedAt": "2026-11-03T12:00:00.000Z",
    "habits": [{
      "id": "…", "createdAt": "…Z", "updatedAt": "…Z", "deletedAt": null,
      "name": "Ler", "iconKey": "reading", "scheduleType": "weekdays",
      "weekdaysMask": 21, "startDate": "2026-10-01", "sortOrder": 0,
      "archivedAt": null, "reminderTime": "07:30"
    }],
    "checkIns": [{
      "id": "…", "createdAt": "…Z", "updatedAt": "…Z", "deletedAt": null,
      "habitId": "…", "date": "2026-10-14", "completedAt": "…Z"
    }],
    "settings": {}
  }
  ```

  Instants are ISO-8601 UTC with milliseconds (the database precision); the parser rejects an instant without a zone. `settings` is reserved and always `{}` in v1; the parser accepts it missing or with any content and ignores it. Unknown extra fields are ignored (forward-compatible within v1).
- **Validation (→ `corrupt`):** missing/empty/duplicate `id`; bad instant; `name` not valid per `HabitName` (1–60 chars, normalised); empty `iconKey`; `scheduleType` not `daily`/`weekdays`, `weekdaysMask` outside 1..127 or inconsistent with the type (`daily` ⇔ 127); bad `startDate`/`date`; negative or non-integer `sortOrder`; `reminderTime` not `null` or `HH:mm`; two live check-ins for one (habit, date) in the file; a check-in whose `habitId` is neither in the file nor in the database (checked in `prepareImport` against `BackupStore.habitIds()`, which includes soft-deleted habits). Not JSON, not an object, or `format` ≠ `"habloom-backup"` → `notABackup` (an empty file is not JSON). `version` not a positive integer → `corrupt`; greater than 1 → `newerVersion`.
- Docs: `docs/architecture/data-model.md` (`app_settings` columns and v5; full export format, validation and merge rules); `docs/architecture/overview.md` (`backup/` layers, `core/settings/`, `DriftBackupStore` exception to rule 4's spirit explained below); `docs/architecture/tech-stack.md` (backup row becomes `file_picker` only; `path_provider` / `share_plus` not used).

## Files

| Layer | File | Change |
|---|---|---|
| core | `lib/core/settings/app_settings_table.dart` | new: `AppSettings` table (`AppSettingRow`) |
| core | `lib/core/settings/app_settings_dao.dart` | new: `watchValue(key)`, `getValue(key)`, `upsert(key, value, now, newId)` (keeps `id`/`createdAt` of an existing key) |
| core | `lib/core/settings/app_settings_store.dart` | new: `AppSettingsStore` (`Stream<String?> watch(key)`, `Future<void> write(key, value)`) on the DAO, with `Clock` and `IdGenerator` |
| core | `lib/core/settings/app_settings_providers.dart` | new: `appSettingsStoreProvider` (keepAlive) |
| core | `lib/core/db/app_database.dart` | modify: add `AppSettings` / `AppSettingsDao`, `schemaVersion` 5, `from4To5` |
| core | `drift_schemas/default/drift_schema_v5.json`, `app_database.steps.dart`, `test/core/db/generated/…` | generated |
| domain | `lib/features/backup/domain/backup_records.dart` | new: freezed `BackupHabit`, `BackupCheckIn` (all columns), `isDeleted` |
| domain | `lib/features/backup/domain/backup_document.dart` | new: freezed `BackupDocument` (`exportedAt`, `habits`, `checkIns`), `currentVersion = 1`, `formatId`, `liveHabitCount`, `liveCheckInCount`, `fileNameFor(LocalDate)` |
| domain | `lib/features/backup/domain/backup_codec.dart` | new: `BackupCodec.encode(document) → String`; `BackupCodec.parse(String) → BackupParseResult`; `danglingCheckIns(document, Set<String> localHabitIds)` |
| domain | `lib/features/backup/domain/backup_parse_result.dart` | new: sealed `BackupParseResult` (`BackupParsed(document)` / `BackupRejected(BackupParseError)`), enum `BackupParseError { notABackup, newerVersion, corrupt }` |
| domain | `lib/features/backup/domain/backup_merge.dart` | new: `BackupSnapshot` (local habits + check-ins), `BackupMergePlan` (`habitWrites`, `checkInWrites` deleted-first, `habitsChanged`, `checkInsChanged`, `isEmpty`), `planMerge({local, incoming, now})` |
| domain | `lib/features/backup/domain/backup_store.dart` | new: interface `BackupStore` (`snapshot()`, `habitIds()`, `merge(document, now) → BackupMergePlan`) |
| domain | `lib/features/backup/domain/backup_files.dart` | new: interface `BackupFiles` (`save(fileName, bytes) → bool saved`, `pick() → List<int>?`) |
| data | `lib/features/backup/data/backup_row_mapper.dart` | new: `HabitRow`/`CheckInRow` ↔ `BackupHabit`/`BackupCheckIn` |
| data | `lib/features/backup/data/drift_backup_store.dart` | new: `BackupStore` on `AppDatabase` (snapshot in a transaction; merge = read + `planMerge` + ordered `insertOnConflictUpdate` in one transaction) |
| data | `lib/features/backup/data/file_picker_backup_files.dart` | new: `BackupFiles` on `FilePicker.platform` (`saveFile(fileName:, bytes:)`; `pickFiles(type: FileType.any, withData: true)`, reads `bytes` or the path) |
| application | `lib/features/backup/application/backup_providers.dart` | new: `backupStoreProvider`, `backupFilesProvider`, `lastExportProvider` |
| application | `lib/features/backup/application/backup_controller.dart` | new: `BackupController` + outcome types (below) |
| presentation | `lib/features/backup/presentation/backup_screen.dart` | new: AppBar "Backup e dados", two cards, buttons with progress, dialog, snackbars |
| presentation | `lib/features/backup/presentation/widgets/backup_info_card.dart` | new: themed card with stroke icon, title, body, optional children (both cards use it) |
| presentation | `lib/features/backup/presentation/backup_formatting.dart` | new: `backupDate(l10n, DateTime instant)` (`DateFormat.yMMMd(localeName)` of `toLocal()`: "3 de nov. de 2026" / "Nov 3, 2026") |
| presentation | `lib/features/habits/presentation/widgets/today_header.dart` | modify: logo row gets a trailing `IconButton(LucideIcons.settings)`, tooltip / label `todayBackupButton`, `context.push(AppRoutes.backup)`; 48 dp |
| app | `lib/app/router.dart` | modify: `AppRoutes.backup = '/today/backup'`, `GoRoute('backup', parentNavigatorKey: rootNavigatorKey)` declared before `habits/...` under `/today` |
| deps | `pubspec.yaml`, `pubspec.lock` | modify: `file_picker` |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys below |
| docs | `docs/architecture/{data-model,overview,tech-stack}.md` | modify (see Data model changes) |

Placement note: the backup store reads the `habits` and `check_ins` tables through `AppDatabase` (core/db) rather than through `HabitsDao`/`CheckInsDao` or new repository methods. That keeps rule 4 literally (no import of another feature's `data/`) and keeps tombstone access out of the habits and check-ins repositories, whose contracts hide deleted rows. It is the same kind of exception rule 9 already grants `core/db`; overview.md will say so. No ADR is needed because no rule is broken; say so if you prefer an ADR anyway.

### l10n keys

Counts are separate plural keys passed as strings into the sentences, so no message needs two plurals.

| Key | pt-BR | en-US |
|---|---|---|
| `todayBackupButton` | Backup e dados | Backup and data |
| `backupTitle` | Backup e dados | Backup and data |
| `backupAutoTitle` | Backup automático | Automatic backup |
| `backupAutoBody` | O Android pode guardar uma cópia do Habloom na sua conta Google e restaurá-la quando você trocar de celular. Isso é controlado nas configurações do sistema. | Android can keep a copy of Habloom in your Google account and restore it when you change phones. This is controlled in the system settings. |
| `backupManualTitle` | Backup manual | Manual backup |
| `backupManualBody` | Salve todos os seus hábitos e check-ins em um arquivo. Use-o para restaurar seus dados em outro celular. | Save all your habits and check-ins to a file. Use it to restore your data on another phone. |
| `backupLastExport(date)` | Último backup: {date} | Last backup: {date} |
| `backupNeverExported` | Você ainda não exportou seus dados. | You haven't exported your data yet. |
| `backupExportButton` | Exportar dados | Export data |
| `backupImportButton` | Importar dados | Import data |
| `backupExporting` | Exportando dados | Exporting data |
| `backupImporting` | Importando dados | Importing data |
| `backupHabitCount(count)` | {count, plural, =1{1 hábito} other{{count} hábitos}} | {count, plural, =1{1 habit} other{{count} habits}} |
| `backupCheckInCount(count)` | {count, plural, =1{1 check-in} other{{count} check-ins}} | {count, plural, =1{1 check-in} other{{count} check-ins}} |
| `backupImportConfirmTitle` | Importar backup? | Import backup? |
| `backupImportConfirmBody(date, habits, checkIns)` | Backup de {date} com {habits} e {checkIns}. Os dados serão mesclados com os deste celular; o que for mais recente prevalece. | Backup from {date} with {habits} and {checkIns}. The data will be merged with this phone's; whatever is most recent wins. |
| `backupImportConfirmAction` | Importar | Import |
| `backupExportSuccess` | Backup exportado. | Backup exported. |
| `backupExportError` | Não foi possível exportar. Tente de novo. | Couldn't export. Try again. |
| `backupImportSuccess(habits, checkIns)` | Backup importado: {habits} e {checkIns} atualizados. | Backup imported: {habits} and {checkIns} updated. |
| `backupImportUpToDate` | Seus dados já estavam atualizados. | Your data was already up to date. |
| `backupImportErrorNotBackup` | Esse arquivo não é um backup do Habloom. | This file isn't a Habloom backup. |
| `backupImportErrorNewerVersion` | Esse backup foi feito por uma versão mais nova do Habloom. Atualize o app e tente de novo. | This backup was made by a newer version of Habloom. Update the app and try again. |
| `backupImportErrorCorrupt` | Não foi possível ler esse backup. O arquivo pode estar corrompido. | Couldn't read this backup. The file may be corrupted. |
| `backupImportErrorFailed` | Não foi possível importar. Tente de novo. | Couldn't import. Try again. |

"Cancelar" reuses `commonCancel`. `backupImportErrorFailed` is **new to the spec**: AC13 asks for "an error" when the merge fails (or the picked file cannot be read) but the spec gives no text; the spec's Messages section gets this line in the same change.

Plural agreement: pt "atualizados" follows the counts as in the spec's example; with `=1` the sentence reads "1 hábito e 1 check-in atualizados", which is correct Portuguese (plural adjective for a compound subject).

## Providers and state

| Provider | Kind | Exposes |
|---|---|---|
| `appSettingsStoreProvider` | `Provider<AppSettingsStore>`, keepAlive | key/value store on `appDatabaseProvider`, `clockProvider`, `idGeneratorProvider` |
| `backupStoreProvider` | `Provider<BackupStore>`, keepAlive | `DriftBackupStore(appDatabase)`; overridable |
| `backupFilesProvider` | `Provider<BackupFiles>`, keepAlive | `FilePickerBackupFiles`; tests override with `FakeBackupFiles` |
| `lastExportProvider` | `StreamProvider<DateTime?>` | `backup.lastExportAt` decoded to a UTC instant; `null` before any export or if the stored value is malformed |
| `backupControllerProvider` | `Notifier<BackupBusy>` (`idle` / `exporting` / `importing`) | `export() → ExportOutcome {saved, cancelled, failed}`; `prepareImport() → ImportPreparation` (`cancelled`, `rejected(BackupParseError)`, `unreadable`, `ready(BackupDocument)` with counts and `exportedAt`); `confirmImport(document) → ImportOutcome` (`merged(habitsChanged, checkInsChanged)`, `failed`); `cancelImport()`. A call while not `idle` returns at once without acting (AC17). |
| `habitsProvider`, `checkInsProvider`, `reminderSyncProvider`, `clockProvider` | existing | unchanged; they react to the merge through Drift streams |

The busy state spans `prepareImport` → dialog → `confirmImport`/`cancelImport`, so the buttons stay disabled while the dialog is open. Time comes from `clockProvider` only (`now()` for `exportedAt`, merge `now`, settings timestamps; `today()` for the file name).

## New dependencies

| Package | Why | Alternatives |
|---|---|---|
| `file_picker` (latest stable at implementation, caret range) | Android "save as" (`saveFile` with bytes, through the Storage Access Framework, so it reaches Drive and other providers without storage permissions) and the open-file picker returning bytes. Already listed for backup in tech-stack.md. | A `MethodChannel` in `MainActivity` with `ACTION_CREATE_DOCUMENT` / `ACTION_OPEN_DOCUMENT`: no dependency but more Kotlin to own and test, and nothing for iOS later. `share_plus` is out of scope (spec: no share sheet). |

`path_provider` and `share_plus`, also listed in tech-stack.md for backup, are **not** added (the picker writes and reads the user's chosen location; no temp file is needed). tech-stack.md is updated to match.

## Test plan

| AC | Test type | Test file |
|---|---|---|
| AC1 | widget | `test/features/habits/presentation/widgets/today_header_test.dart` (icon present, tap → `/today/backup`); `test/features/backup/presentation/backup_screen_test.dart` (both cards, titles, bodies, buttons) |
| AC2 | widget + application | `backup_screen_test.dart` (no export → "Você ainda não exportou seus dados."; `FakeClock` at 2026-11-03, export → "Último backup: 3 de nov. de 2026"); `test/features/backup/application/backup_controller_test.dart` (file DB closed and reopened → `lastExportProvider` still 2026-11-03) |
| AC3 | unit, table-driven | `test/features/backup/domain/backup_codec_test.dart` (active, archived, deleted habits, with/without reminder, unknown icon key; live and deleted check-ins → every field, `format`, `version`, `exportedAt`; parse(encode(doc)) == doc); `test/features/backup/data/drift_backup_store_test.dart` (snapshot of an in-memory DB holds tombstones; rows → records → rows equal) |
| AC4 | application + widget | `backup_controller_test.dart` (`FakeBackupFiles` receives `habloom-backup-2026-11-03.json`; cancel → `cancelled`, last export unchanged; gateway throws → `failed`, unchanged); `backup_screen_test.dart` (cancel → no snackbar; failure → "Não foi possível exportar. Tente de novo.") |
| AC5 | unit, table-driven | `backup_codec_test.dart` (empty string, not JSON, JSON array, wrong/missing `format` → `notABackup`; `version: 2` → `newerVersion`; `version: 0`/`"1"`, and one row per validation rule in "Data model changes" → `corrupt`; valid v1 with empty lists, missing `settings`, extra fields → parsed); `danglingCheckIns` cases (habit in file, in DB only, deleted in DB, nowhere) |
| AC6 | application + widget | `backup_controller_test.dart` (each invalid file → matching `rejected`, DB rows identical before/after; dangling check-in → `corrupt`); `backup_screen_test.dart` (the three messages, no dialog) |
| AC7 | widget | `backup_screen_test.dart` (dialog "Importar backup?", "Backup de 3 de nov. de 2026 com 4 hábitos e 120 check-ins…", counts exclude tombstones; "Cancelar" → DB unchanged, buttons enabled again) |
| AC8 | unit, table-driven + data | `test/features/backup/domain/backup_merge_test.dart` (unknown id → insert; file newer → replace; file older / equal → keep; newer tombstone → soft delete; newer live → restore; for habits and check-ins; plan never drops a local row); `drift_backup_store_test.dart` (applied plan: row count never decreases, every local id still present) |
| AC9 | unit + data | `backup_merge_test.dart` (two live rows for one (habit, date): newer stays live, tie keeps local, loser gets `deletedAt = updatedAt = now`; order gaps / duplicates / imported habits → `0..n-1` by (`sortOrder`, `createdAt`, `id`), only changed habits written); `drift_backup_store_test.dart` (merge never trips the partial unique index; resulting order is `0..n-1`) |
| AC10 | application (provider graph on in-memory DB) | `test/features/backup/application/backup_import_flow_test.dart` (empty DB, confirm import → `todayBoardProvider`, `habitDetailProvider`, `agendaPageProvider`, `metricsBoardProvider` show the habits, check-ins, streaks and garden levels from the file, same container, no restart) |
| AC11 | application | `backup_import_flow_test.dart` (`FakeReminderScheduler`: after import a habit with `reminderTime` 07:30 has its pending notifications per `planReminders`) |
| AC12 | unit + application | `backup_merge_test.dart` (merge of a doc into the result of merging it → empty plan); `backup_controller_test.dart` (second import → `merged(0, 0)`; same-phone export imported back → `merged(0, 0)`, rows unchanged); `backup_screen_test.dart` ("Seus dados já estavam atualizados.") |
| AC13 | data + application | `drift_backup_store_test.dart` (a test-only SQLite trigger `RAISE(ABORT)` on one check-in insert → `merge` throws, every table equal to before); `backup_controller_test.dart` (→ `ImportOutcome.failed`); `backup_screen_test.dart` ("Não foi possível importar. Tente de novo.") |
| AC14 | config test + application + manual | `test/android/backup_rules_test.dart` (both XML files include `app_flutter/habloom.sqlite` in cloud backup and device transfer; if the connection uses WAL, the `-wal` file is included too, or the test asserts the journal mode is not WAL); `test/features/backup/application/restore_start_test.dart` (a database file written by one container is opened by a fresh container, as after a restore: habits and check-ins present, `ReminderSync` schedules pending reminders); manual: `adb shell bmgr backupnow app.habloom.habloom`, uninstall, reinstall → data and reminders back |
| AC15 | migration + data | `test/core/db/migration_test.dart` (v1…v4 → v5; v4 data survives; `app_settings` empty); `test/core/settings/app_settings_store_test.dart` (write, overwrite keeps `id`/`createdAt` and bumps `updatedAt`, watch emits) |
| AC16 | tool + widget | `test/tool/check_arb_parity_test.dart` (existing); `backup_screen_test.dart` en-US smoke ("Last backup: Nov 3, 2026", dialog and plural counts in English) |
| AC17 | widget (a11y) | `test/features/backup/presentation/backup_accessibility_test.dart` (header icon label "Backup e dados", button labels, `meetsGuideline(androidTapTargetGuideline)` and `labeledTapTargetGuideline`; with a `FakeBackupFiles` that completes on demand, both buttons are disabled and show progress during export and during import, and a second tap does nothing) |

Test helpers: `test/helpers/fake_backup_files.dart` (`FakeBackupFiles`: records saved name and bytes, scripted pick result, cancel, throw, `Completer`-driven delay) and `test/helpers/backup_fixtures.dart` (`BackupHabit` / `BackupCheckIn` builders, a sample document). `FakeBackupFiles` joins the default overrides in `pump_app.dart` / `provider_helpers.dart`, so no test touches the plugin.

## Risks and mitigations

- **SQLite WAL and Auto Backup:** if the connection runs in WAL mode, recent writes may sit in `habloom.sqlite-wal`, which the backup rules do not include. Mitigation: `backup_rules_test.dart` checks the journal mode the app's connection uses against the rules; if WAL is on, add the `-wal` (and `-shm`) files to both XML files in the same change.
- **`file_picker` on Android:** the `json` extension filter is unreliable across providers (MIME types vary: `application/json`, `application/octet-stream`). Mitigation: `FileType.any`; the content is validated anyway, and a non-backup file gets "Esse arquivo não é um backup do Habloom." Some providers return a path instead of bytes; the gateway reads either. Device check with Drive and local storage (manual task).
- **Large files:** years of check-ins are a few thousand rows (~1 MB of JSON); parsing on the UI isolate could drop frames. Mitigation: parse and plan with `Isolate.run` in the controller if a 5-year fixture (≈ 20 habits × 1800 days) takes more than ~16 ms in a benchmark test; otherwise keep it simple. Writes are one transaction on the drift isolate already.
- **Clock skew between phones:** last write wins trusts each phone's clock; a phone set years ahead would win every conflict. Accepted for MVP (same rule as Phase 2 sync, spec OQ2); noted in data-model.md.
- **Collision loser timestamps:** the soft-deleted collision loser gets `updatedAt = now`, which is a new local change. That is intended (it must win against the stale live copy on the next merge) and is what makes a repeated import idempotent.
- **Merge vs. concurrent writes:** the reminder "Marcar como feito" can write from the background isolate during an import. The read-plan-write happens inside one transaction on the shared drift isolate, so the background write is serialised before or after it, never in between.
- **Busy state and navigation:** leaving the screen mid-operation must not leave the controller stuck `busy`. Mitigation: the controller resets to `idle` in `finally`; the dialog is shown by the screen, and `cancelImport()` runs if it is dismissed by back or tap outside.

## Implementation notes

Deviations found while implementing (2026-11-05), each covered by tests:

- **Large files (T19):** a 5-year fixture (20 habits × 1800 days, 36 000 check-ins) is **9.1 MB** of JSON, not ~1 MB. Measured on the dev machine (medians of 5): parse 230–245 ms, `planMerge` into an empty snapshot 19–24 ms, into a full one 12 ms. Both exceed the ~16 ms budget, so encoding (export), UTF-8 decoding + parsing (import) and merge planning run on another isolate through `backupRunnerProvider` (`Isolate.run`; a `BackgroundRunner` typedef in `domain/`). `DriftBackupStore.merge` awaits the planning isolate inside its transaction. Tests run the work inline by default (`fakeBackupOverrides`), and dedicated tests run it through `Isolate.run` (controller round trip, store merge, benchmark).
- **`file_picker` 13.x API:** the plugin now exposes static methods. The gateway calls `FilePicker.saveFile(fileName:, bytes:, mimeType: 'application/json')` (`null` → cancelled) and `FilePicker.pickFile()` (type `any`) followed by `PlatformFile.readAsBytes()`, which reads content URIs and paths alike; `withData` no longer exists. Tests replace `FilePickerPlatform.instance` with a fake.
- **Non-UTF-8 files:** bytes that are not UTF-8 text cannot be JSON, so they are `rejected(notABackup)` ("Esse arquivo não é um backup do Habloom."), as the spec's "not JSON" rule and the T29 image check require. `unreadable` is only for a picker/read exception.
- **Merge stamp:** rows the merge itself changes (collision losers, renumbered habits) get `updatedAt = now`, or 1 ms after the row's own `updatedAt` if that is later (a phone whose clock ran ahead). Otherwise a file row from the future would beat the stamped tombstone on the next import and the import would not be idempotent.
- **Busy calls:** `export()` / `prepareImport()` while busy return `ExportOutcome.cancelled` / `ImportCancelled` (no message), so no extra outcome type was added.
- **Auto Backup and WAL (T21):** the app's connection (`drift_flutter`, no `setup`) runs in SQLite's default `delete` journal mode, not WAL, so `habloom.sqlite` alone holds every committed write and the backup rules need no `-wal` / `-shm` entries. `test/android/backup_rules_test.dart` opens the real connection (`openAppDatabaseConnection` gained test-only `databasePath` / `tempDirectoryPath` parameters) and fails if WAL is ever turned on without updating both XML files.
- **Today header:** the settings button sits beside the whole header column (logo, date, greeting) rather than in the logo row, so the 48 dp target does not make the header taller. Its label is the icon's `semanticLabel` plus a tooltip, both `todayBackupButton`.
- **Confirmation dialog:** while it is open both buttons stay disabled (busy `importing`), but the import button shows no spinner: nothing runs while the user decides.
- **Plurals:** `backupHabitCount` / `backupCheckInCount` also have `=0` branches: gen-l10n turns `=1` into `one`, and pt `one` covers 0 ("0 hábitos", not "1 hábito").
