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

Timestamps are `IntColumn` + `UtcMillisConverter` (Drift's `DateTimeColumn` would store seconds).

Not added yet: `color_key` (the accent comes from the icon, spec 001 OQ3) and `reminder_time` (`HH:mm` local, comes with spec 006 in its own migration).

Schedule changes: for MVP the current schedule applies to all history. If historical accuracy is needed later, add a `habit_schedule_versions` table (ADR required).

### `check_ins`

| Column | Type | Notes |
|---|---|---|
| `habit_id` | TEXT FK → habits.id | |
| `date` | TEXT | LocalDate `yyyy-MM-dd` |
| `completed_at` | INTEGER | UTC instant of the tap |

Unique index on (`habit_id`, `date`) among non-deleted rows. Un-checking soft-deletes the row; checking again restores or re-creates it.

### `app_settings`

Key/value table (`key` TEXT PK, `value` TEXT JSON): onboarding done, first weekday, notification preferences, last export date.

## Derived (not stored)

| Value | Computed from | Where |
|---|---|---|
| Streak, best streak, shield level, at-risk | habit schedule + check-ins + today | `features/streaks/domain/streak_calculator.dart` |
| Daily progress, garden level | scheduled habits + check-ins for a date | `features/agenda/domain/` |
| Completion rates, weekly series, 6-week grid, insights | habits + check-ins over a range | `features/metrics/domain/` |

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
