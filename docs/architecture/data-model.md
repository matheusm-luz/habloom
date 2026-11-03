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

Key/value table (`key` TEXT PK, `value` TEXT JSON): onboarding done, first weekday, notification preferences, last export date.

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

```json
{
  "format": "habloom-backup",
  "version": 1,
  "exportedAt": "2026-10-15T12:00:00Z",
  "habits": [ { "id": "...", "name": "...", "...": "..." } ],
  "checkIns": [ { "id": "...", "habitId": "...", "date": "2026-10-14", "...": "..." } ],
  "settings": { }
}
```

Import merges by `id` using `updated_at` (last write wins), the same rule planned for Phase 2 sync.

Habits carry an optional `reminderTime` (`"HH:mm"` or `null`) from schema v4 on (spec 006). Scheduled notifications are not exported: the app plans them again from the habits on start.
