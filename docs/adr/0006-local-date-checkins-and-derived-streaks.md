# 0006. Key check-ins by local date; derive streaks and metrics

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

"Did I do it today?" is a question about a **calendar day in the user's time zone**, not an instant. Storing timestamps and deriving the day later breaks with travel, DST and midnight edge cases. Streaks, shield state and metrics depend on all past check-ins; storing them as counters drifts out of sync when a past day is edited or data is imported.

## Decision

1. A check-in is identified by (`habit_id`, `date`), where `date` is a **LocalDate** (`yyyy-MM-dd`) computed from the device's local time when the user taps. `completed_at` (UTC) is stored only for auditing.
2. "Today" always comes from an injected `Clock` (`core/time`). Code never calls `DateTime.now()` directly.
3. **Streak, best streak, shield level, at-risk, garden level and metrics are derived** by pure functions from (habit schedule, check-ins, today). They are not stored. A rebuildable cache may be added later if profiling demands it.
4. Streak algorithm (to be detailed and fully tested in spec 002):
   - Walk the habit's **scheduled days** backwards from yesterday (today counts if checked; never as a miss).
   - Completed scheduled days add 1 to the streak.
   - Consecutive misses are tolerated up to `shield(streak) - 1`, where the shield size is 2 (streak 1–20), 3 (21–65), 4 (66+). The miss run that reaches the shield size resets the streak.
   - Tolerated misses do not add to the streak.
   - **At risk** = the most recent scheduled day(s) before today were missed but the shield is not exhausted.
   - Non-scheduled days and days before `start_date` are ignored.

## Alternatives considered

- **Timestamps only:** ambiguous day boundaries.
- **Stored streak counters updated on check-in:** fast reads, but incorrect after edits or imports, and hard to test.

## Consequences

- Positive: correct across time zones; past edits and imports "just work"; the core logic is pure and table-testable.
- Negative: computation cost grows with history. That is fine for years of daily data on device; revisit with a cache if needed.
- Open question for spec 002: whether the shield size is chosen by the streak value **before** the miss run (proposed) or recomputed during it.
  - **Resolved by spec 002:** misses never change the streak value, so both readings give the same shield. The engine (`StreakCalculator`) walks the scheduled days **forward** from the start date, which gives the same streak as walking backwards and also yields the best streak in the same pass. No change to the decision.
