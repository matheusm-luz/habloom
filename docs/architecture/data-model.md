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

| Column | Type | Notes |
|---|---|---|
| `name` | TEXT | 1–60 chars |
| `icon_key` | TEXT | Key into the curated icon set |
| `color_key` | TEXT NULL | Optional accent token |
| `schedule_type` | TEXT | `daily` \| `weekdays` |
| `weekdays_mask` | INTEGER | Bitmask Mon=1 … Sun=64; `127` for daily |
| `start_date` | TEXT | LocalDate; days before it are not scheduled |
| `reminder_time` | TEXT NULL | `HH:mm` local |
| `sort_order` | INTEGER | Order on Today |
| `archived_at` | INTEGER NULL | Archived (hidden, history kept) |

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
