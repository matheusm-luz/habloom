# 007. Backup

- **Status:** Done
- **Roadmap:** Phase 1, row 007 ([roadmap](../../product/roadmap.md)); feature [F7. Backup](../../product/features.md#f7-backup)
- **Related ADRs:** [0002](../../adr/0002-local-first-drift.md), [0005](../../adr/0005-no-auth-in-mvp-supabase-later.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Habloom has no accounts (ADR 0005), so all habits and check-ins live only on the phone. Losing or changing the phone must not mean losing months of streaks. Android Auto Backup already copies the database to the user's Google account, but it is best-effort and invisible. This spec gives the user a manual, explicit way to save all their data to a file and to bring it back, and tells them what Auto Backup does.

## User stories

- As a user, I want to export all my habits and check-ins to a file so that I keep a copy I control.
- As a user, I want to import that file on a new phone (or after reinstalling) so that my streaks, history and reminders come back.
- As a user, I want to know when I last exported so that I know whether my copy is recent.
- As a user, I want to be told clearly if a file is not a Habloom backup or cannot be read so that I do not damage my data.
- As a user, I want to understand that Android may also back up the app automatically so that I know what is already protected.

## Scope

**In:**
- A "Backup" screen with: Auto Backup explanation, "Exportar dados", "Importar dados", last export date.
- An entry point to that screen: a settings icon in the Today header.
- Export to a location the user picks with the system "save as" picker.
- Export of all habits (active, archived and deleted tombstones) and all check-ins (live and soft-deleted) to one versioned JSON file (format in [data model](../../architecture/data-model.md#export-format-json)).
- Import of such a file, with a confirmation step showing what the file contains.
- Merge on import by `id`, last write wins by `updatedAt` (the rule planned for Phase 2 sync).
- Validation and error states: wrong file, corrupt file, newer format version, empty file.
- After import: streaks, shield, garden, metrics and reminders reflect the imported data without a restart.
- Keeping Android Auto Backup of the database working (already configured in spec 000) and checking that a restore brings the data back.

**Out:**
- Cloud backup / sync, accounts (Phase 2).
- Scheduled or automatic exports, export reminders or nudges for old backups.
- Sharing the file through the share sheet (the "save as" picker already reaches Drive and other providers).
- A "replace everything" import mode.
- Encryption or password-protected files.
- CSV or other formats; importing data from other habit apps.
- Choosing which habits to export or import (always everything).
- Undo of an import.
- A general settings screen with other options (language, theme, first weekday).
- An in-app on/off switch for Auto Backup (Android controls it in system settings).

## Rules and behaviour

### Export

- Exports everything in the database: every habit row (active, archived, soft-deleted) and every check-in row (live and soft-deleted), with all convention columns (`id`, `createdAt`, `updatedAt`, `deletedAt`). Tombstones are included so that a deletion also travels to the other phone on merge.
- Habit fields include the reminder time (spec 006). Scheduled OS notifications and the notification permission are not exported.
- The file is JSON with `format: "habloom-backup"`, `version: 1` and `exportedAt` (UTC instant).
- File name: `habloom-backup-yyyy-MM-dd.json`, with today's local date.
- Export works with zero habits (the file has empty lists).
- After a successful export the app stores the export date and shows it as "Último backup: 3 de nov. de 2026". Before any export it shows "Você ainda não exportou seus dados."
- If the user cancels choosing a destination, nothing changes and no message is shown.
- If writing fails, an error message is shown and the last export date does not change.

### Import

1. The user picks a file with the system file picker.
2. The app reads and validates it **before writing anything**:
   - not JSON, or `format` is not `"habloom-backup"` → "Esse arquivo não é um backup do Habloom."
   - `version` greater than the app supports → "Esse backup foi feito por uma versão mais nova do Habloom. Atualize o app e tente de novo."
   - JSON is a Habloom backup but a record is invalid (missing id, bad date, bad schedule, check-in pointing to a habit not in the file nor in the database) → "Não foi possível ler esse backup. O arquivo pode estar corrompido." Nothing is imported (all or nothing).
3. A confirmation dialog shows the file's export date and how many habits and check-ins it contains (non-deleted rows), with "Importar" and "Cancelar".
4. On confirm, the merge runs in **one transaction** (all or nothing):
   - a record whose `id` does not exist locally is inserted;
   - a record whose `id` exists locally is replaced only if the file's `updatedAt` is newer; otherwise the local one is kept;
   - tombstones follow the same rule: a newer deleted row in the file soft-deletes the local one; a newer live row restores it;
   - nothing is ever hard-deleted.
5. After the merge, invariants still hold: at most one live check-in per (habit, date) (if the merge would create two, the one with the newer `updatedAt` stays live and the other is soft-deleted); habit order stays a valid `0..n-1` sequence over non-deleted habits.
6. A success message shows what changed: "Backup importado: 4 hábitos e 120 check-ins atualizados." When nothing was newer: "Seus dados já estavam atualizados."
7. Streaks, shield, garden levels and metrics are derived from the merged check-ins (ADR 0006); nothing derived is read from the file.
8. Reminders are re-planned from the merged habits (spec 006 rules).

- Importing the same file twice changes nothing the second time.
- Importing a file exported from the same phone changes nothing.
- Import on an empty app (new phone) restores everything from the file.

### Auto Backup

- The database file is included in Android Auto Backup and device-to-device transfer (configured in spec 000). Notification state and caches are not.
- The screen explains it in one sentence; the app cannot see whether Auto Backup is on or when it last ran, so it shows no status.
- After an Auto Backup restore, the app opens with the restored data and re-plans reminders on start (spec 006).

## UX

No artboard in the design canvas yet; the screen follows the app's theme tokens, stroke icons and card style.

### Entry point

A stroke "settings" icon button in the Today header (accessible name "Backup e dados") opens the Backup screen. There is no general settings screen (OQ1).

### Backup screen ("Backup e dados")

- **Card "Backup automático"** (cloud stroke icon): "O Android pode guardar uma cópia do Habloom na sua conta Google e restaurá-la quando você trocar de celular. Isso é controlado nas configurações do sistema."
- **Card "Backup manual"** (file stroke icon): "Salve todos os seus hábitos e check-ins em um arquivo. Use-o para restaurar seus dados em outro celular."
  - Last export line: "Último backup: 3 de nov. de 2026" or "Você ainda não exportou seus dados."
  - Primary button "Exportar dados".
  - Secondary button "Importar dados".
- While exporting or importing: the buttons are disabled and show progress; the screen cannot start a second operation.

### Import confirmation dialog

- Title: "Importar backup?"
- Body: "Backup de 3 de nov. de 2026 com 4 hábitos e 120 check-ins. Os dados serão mesclados com os deste celular; o que for mais recente prevalece."
- Actions: "Cancelar", "Importar".

### Messages (snackbar)

- Export success: "Backup exportado."
- Export error: "Não foi possível exportar. Tente de novo."
- Import success: "Backup importado: {habits} hábitos e {checkIns} check-ins atualizados." / "Seus dados já estavam atualizados."
- Import errors: the three texts from "Import" above.
- Import failure (the picked file cannot be read, or the merge fails and is rolled back, AC13): "Não foi possível importar. Tente de novo."

All touch targets at least 48×48 dp; buttons and the header icon have accessible labels; no emoji.

## Acceptance criteria

- [x] AC1: Given the Today screen, when the user taps the backup entry point, then the "Backup e dados" screen opens with the Auto Backup card and the manual backup card.
- [x] AC2: Given no export yet, then the screen shows "Você ainda não exportou seus dados."; after a successful export on 2026-11-03, then it shows "Último backup: 3 de nov. de 2026" (also after restarting the app).
- [x] AC3 (domain, table-tested): given habits (active, archived, deleted, with and without reminder) and check-ins (live and soft-deleted), the exported document contains every row with all fields, `format: "habloom-backup"`, `version: 1` and `exportedAt`; decoding it back yields equal records (round trip).
- [x] AC4: When the user exports, then the suggested file name is `habloom-backup-<today>.json`; when the user cancels the destination, then no message is shown and the last export date does not change.
- [x] AC5 (domain, table-tested): parsing rejects a non-JSON file, a wrong `format`, a newer `version`, and a document with an invalid record, each with its own error, and accepts a valid v1 document (including empty lists).
- [x] AC6: Given an invalid file, when the user imports it, then the matching error message is shown and the database is unchanged.
- [x] AC7: Given a valid file, when the user picks it, then the confirmation dialog shows its export date and its habit and check-in counts; on "Cancelar" nothing changes.
- [x] AC8 (domain/data, table-tested): merge inserts unknown ids, replaces a local record only when the file's `updatedAt` is newer, keeps the local record otherwise, applies newer tombstones as soft deletes and newer live rows as restores, and never hard-deletes.
- [x] AC9: After a merge, there is at most one live check-in per (habit, date) and habit order is a valid sequence.
- [x] AC10: Given an empty app, when the user imports a backup, then Today, Habit detail, Agenda and Metrics show the imported habits, check-ins, streaks and garden without a restart.
- [x] AC11: Given an imported habit with a reminder, then its notifications are pending per spec 006 after the import.
- [x] AC12: Importing the same file twice reports "Seus dados já estavam atualizados." the second time and changes nothing.
- [x] AC13: If the merge fails midway, then no imported record is persisted (transaction rolled back) and an error is shown.
- [x] AC14: Given the app's data was restored by Android Auto Backup (or device transfer), when the app opens, then habits and check-ins are present and reminders are re-planned.
- [x] AC15: The last export date is stored locally (schema change, if any, bumps the version with a migration and a migration test).
- [x] AC16: All new strings exist in pt-BR and en-US; dates follow the device locale.
- [x] AC17: The header icon and buttons have accessible labels and targets ≥ 48 dp; buttons are disabled during an operation.

## Open questions

None. Resolved on 2026-11-03:

- OQ1: Entry point is a settings stroke icon in the Today header that opens "Backup e dados" directly; no general settings screen.
- OQ2: Import merges by `id`, last write wins by `updatedAt`; never replaces or wipes local data.
- OQ3: Export uses the system "save as" picker (the user chooses the folder or provider); no share sheet.
- OQ4: Export includes soft-deleted habits and check-ins (tombstones) so deletions travel on merge.
- OQ5: The screen only shows the last export date; no nudge for old backups.

## Changelog

- 2026-11-03: created; open questions OQ1–OQ5 resolved with the product owner; approved.
- 2026-11-05: added the import failure message (AC13), agreed while approving the plan.
- 2026-11-05: implemented; all acceptance criteria verified (automated tests plus the T29 device check); status Done.
