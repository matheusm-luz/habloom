# Data model

Local SQLite database managed by Drift (`lib/core/db/app_database.dart`). This is the logical model; exact columns are finalized in each spec's `plan.md`.

## Conventions (all tables)

| Column | Type | Notes |
|---|---|---|
| `id` | TEXT PK | UUIDv7 (time-ordered, sync-safe) |
| `created_at` | INTEGER | UTC epoch millis |
| `updated_at` | INTEGER | UTC epoch millis, set on every write |
| `deleted_at` | INTEGER NULL | Soft delete; queries filter `deleted_at IS NULL` |

- Timestamps are UTC instants for auditing and sync. **Business dates** (check-in day, start date) are stored as `TEXT 'yyyy-MM-dd'` LocalDate.
- Never hard-delete user data (needed for sync tombstones in Phase 2).
- Every schema change: bump `schemaVersion`, add a step in `MigrationStrategy`, export the schema (`drift_dev schema dump`) and add a migration test.

## Tables

### `habits`

Added in schema v2 (spec 001). Besides the convention columns:

| Column | Type | Notes |
|---|---|---|
| `name` | TEXT | 1–60 chars, trimmed by the domain before writing |
| `icon_key` | TEXT | `HabitIcon.key`, one of 24 stable keys; an unknown key reads as the default icon |
| `schedule_type` | TEXT | `daily` \| `weekdays` |
| `weekdays_mask` | INTEGER | Bitmask Mon=1 … Sun=64; `127` for daily; `CHECK (weekdays_mask BETWEEN 1 AND 127)` |
| `start_date` | TEXT | LocalDate; days before it are not scheduled |
| `sort_order` | INTEGER | One global order over all non-deleted habits (active and archived); rewritten as `0..n-1` on reorder |
| `archived_at` | INTEGER NULL | UTC millis; archived (hidden from Today, history kept) |
| `reminder_time` | TEXT NULL | Local wall-clock reminder time `HH:mm` (24 h, zero-padded), `LocalTimeConverter`; `NULL` = no reminder. Added in schema v4 (spec 006); habits from v3 read `NULL` |

Timestamps are `IntColumn` + `UtcMillisConverter` (Drift's `DateTimeColumn` would store seconds).

Not added yet: `color_key` (the accent comes from the icon, spec 001 OQ3).

Schedule changes: for MVP the current schedule applies to all history. If historical accuracy is needed later, add a `habit_schedule_versions` table (ADR required).

### `check_ins`

Added in schema v3 (spec 002). Besides the convention columns:

| Column | Type | Notes |
|---|---|---|
| `habit_id` | TEXT FK → habits.id | `REFERENCES habits (id)`; habits are never hard-deleted, so the FK never blocks |
| `date` | TEXT | LocalDate `yyyy-MM-dd` the habit was done on |
| `completed_at` | INTEGER | UTC millis of the latest tap; audit only |

- Partial unique index `check_ins_live_habit_date ON check_ins (habit_id, date) WHERE deleted_at IS NULL`: at most one live row per (habit, date), while soft-deleted rows may pile up next to it. Its `habit_id` prefix also serves per-habit queries.
- Foreign keys are enforced: `PRAGMA foreign_keys = ON` runs in `MigrationStrategy.beforeOpen` (SQLite leaves it off by default).
- **Toggle rule** (`DriftCheckInRepository.toggle`, one transaction): if a live row exists, un-checking soft-deletes it (`deleted_at` and `updated_at` set). Otherwise checking **restores the most recently soft-deleted row** for (habit, date) (`deleted_at = NULL`, new `completed_at` and `updated_at`), and inserts a new row only when there is none. A check → uncheck → check cycle reuses one row.
- **Mark done rule** (`DriftCheckInRepository.markDone`, one transaction, used by the reminder action, spec 006): idempotent. With a live row it writes nothing and returns `false`; otherwise it restores or inserts exactly as the toggle does and returns `true`. It never un-checks.
- Editable dates: today and the 7 days before, on scheduled days of the habit, and only while the habit is not archived (`CheckInWindow.canEdit` / `editableDates`, enforced by `CheckInActions`).

### `app_settings`

Added in schema v5 (spec 007). Device-local key/value settings; one row per key. Besides the convention columns (`deleted_at` unused for now):

| Column | Type | Notes |
|---|---|---|
| `key` | TEXT UNIQUE | Namespaced by feature, e.g. `backup.lastExportAt` |
| `value` | TEXT | JSON-encoded value |

Writes go through `AppSettingsStore` (`core/settings/`): an existing key keeps its `id` and `created_at` and gets a new `updated_at`.

| Key | Value | Since |
|---|---|---|
| `backup.lastExportAt` | JSON string, the UTC instant of the last successful export (`"2026-11-03T12:00:00.000Z"`); the screen shows its local date. Not exported: a backup restored on another phone does not claim that phone exported it. It does travel with Android Auto Backup, being in the same database file. | v5 (spec 007) |
| `onboarding.progress` | JSON object: `{"status":"inProgress","step":"welcome"\|"streakShield"\|"firstHabit"\|"notifications","permissionRequested":false}` or `{"status":"done"}`. Missing or malformed reads as "not started". `permissionRequested` records that the habit form already asked for the notification permission, so the Notifications step is skipped after a resume. Device-local: not exported, and an import leaves it unchanged. It travels with Android Auto Backup, being in the same database file. | v5 (spec 008) |

Planned keys: first weekday, notification preferences.

"Not started" also needs the `habits` table to be empty, soft-deleted rows included: `HabitRepository.hasAnyRow()` answers that yes/no question without exposing tombstones (spec 008).

## Derived (not stored)

| Value | Computed from | Where |
|---|---|---|
| Streak, best streak, shield level, at-risk | habit schedule + check-ins + today | `features/streaks/domain/streak_calculator.dart` |
| Daily progress | habits scheduled today + today's check-ins | `features/habits/domain/daily_progress.dart` (stays there; the Agenda reuses it for every date) |
| Garden level | done / total of the habits that count on a date (`Habit.countsOn`) | `features/agenda/domain/garden_level.dart` |
| Per-date progress, flowered days, day details | habits + check-ins + today, for one month | `features/agenda/domain/agenda_page.dart` |
| Per-habit completion rate, times done, days since start | habit schedule + start date + check-ins + today | `features/metrics/domain/habit_stats.dart` |
| 6-week grid (done / missed / pending / not scheduled) | habit schedule + start date + check-ins + today | `features/metrics/domain/recent_weeks_grid.dart` |
| Done days per week (8 weeks) | habit schedule + start date + check-ins + today | `features/metrics/domain/weekly_done_series.dart` |
| Habit detail aggregate | all of the above for one habit | `features/habits/domain/habit_detail.dart` |
| Cross-habit rates, insights | per-habit `countsOn` + check-ins + today, over the Semana / Mês / Ano buckets (rates) and the 56 days before today (insight) | `features/metrics/domain/{completion_tally,metrics_period,metrics_summary,weekday_insight}.dart` |
| Planned reminders (one per habit and date, normal / at-risk body) | habits (reminder, schedule, start date, archive) + check-ins + now, over today … today + 13, at most 300 | `features/reminders/domain/reminder_planner.dart`; the OS notifications are reconciled to it by `reminder_reconciliation.dart`, never stored in the DB |
| Metrics tab aggregate | all non-deleted habits + check-ins + today + selected period (rows and insight: active habits only) | `features/habits/domain/metrics_board.dart` |

## Export format (JSON)

Version 1 (spec 007), written and read by `features/backup/domain/backup_codec.dart`. The file is indented UTF-8 JSON named `habloom-backup-yyyy-MM-dd.json` (the local date of the export). It holds **every** row of `habits` and `check_ins`, archived and soft-deleted ones included, so a deletion also travels on merge.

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

- Instants are ISO-8601 UTC with milliseconds (the database precision); dates `yyyy-MM-dd`; `reminderTime` `HH:mm` or `null`. `iconKey` is kept raw, so an unknown key round-trips.
- `settings` is reserved and always `{}` in v1; the parser accepts it missing or with any content and ignores it. Unknown fields are ignored.
- Scheduled notifications, the notification permission and `app_settings` are not exported: the app plans reminders again from the merged habits.

### Validation (import)

Before anything is written:

- Not UTF-8, not JSON, not an object, or `format` ≠ `"habloom-backup"` → "not a backup".
- `version` greater than 1 → "newer version"; not a positive integer → "corrupt".
- Any invalid record → "corrupt", and nothing is imported: missing / empty / duplicate `id`; an instant without a zone or unparsable; `name` not valid per `HabitName` (1–60 chars after trimming; it is stored trimmed); empty `iconKey`; `scheduleType` not `daily` / `weekdays`, or `weekdaysMask` outside 1..127 or inconsistent with it (`daily` ⇔ 127); a bad `startDate` / `date`; a negative or non-integer `sortOrder`; `reminderTime` not `null` or `HH:mm`; two live check-ins for one (habit, date) in the file; a check-in whose `habitId` is neither in the file nor among the local habits (soft-deleted ones count).

### Merge rules (import)

`planMerge` (`features/backup/domain/backup_merge.dart`), applied by `DriftBackupStore.merge` in **one transaction** (all or nothing). "Newer" means a strictly greater `updatedAt`:

- A row whose `id` is unknown locally is inserted; a known one is replaced only when the file's row is newer. **A tie keeps the local row.** Tombstones are ordinary rows: a newer deleted row soft-deletes, a newer live row restores. Nothing is ever hard-deleted.
- **Collisions:** if the merged set has two live check-ins for one (habit, date) with different ids, the newer stays live (tie: the local row) and the other is written deleted. Its `deletedAt` / `updatedAt` is the merge's `now`, or 1 ms after the row's own `updatedAt` if that is later, so it keeps winning on the next import.
- **Order:** non-deleted habits are renumbered `0..n-1` by (`sortOrder`, `createdAt`, `id`); only habits whose `sortOrder` changes are written, stamped the same way. Deleted habits keep their `sortOrder`.
- Writes go habits first (the foreign key), then check-ins whose final state is deleted, then live ones, so the partial unique index never sees two live rows mid-way.
- The success message counts file rows inserted or replaced (tombstones included) plus local check-ins soft-deleted by a collision; renumbering alone does not count. Importing the same file twice, or a file exported from the same phone, changes nothing.
- **Clock skew:** last write wins trusts each phone's clock; a phone set far ahead wins every conflict. Accepted for the MVP, the same rule as Phase 2 sync.

Streaks, shield, garden levels and metrics are derived from the merged check-ins (ADR 0006); nothing derived is read from the file.
