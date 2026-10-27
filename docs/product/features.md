# Features

Product-level description of the MVP features. Each one becomes one or more specs under [docs/specs/](../specs/). Terms are defined in the [glossary](glossary.md).

## F1. Daily habits

- A habit has: name, icon (stroke icon from a curated set), frequency, optional reminder time, optional color accent.
- Frequency: **daily** or **specific weekdays** (e.g. Mon/Wed/Fri).
- On the Today screen the user marks a habit as done for today (toggle; can undo the same day).
- Past days can be edited from the habit detail or Agenda: today plus the previous 7 days, scheduled days only (decided in spec 002).
- Habits can be archived (hidden, history kept) and deleted (soft delete).

## F2. Streak

- Count of consecutive **scheduled days** completed, shown with a flame icon.
- Days that are not scheduled for the habit neither extend nor break the streak.
- When the streak is lost, the flame disappears and the count goes back to 0.
- Best streak (record) is kept per habit.

## F3. Shield rule

The tolerance to misses grows with the streak length:

| Current streak | Streak resets after |
|---|---|
| 1–20 days | 2 consecutive missed scheduled days |
| 21–65 days | 3 consecutive missed scheduled days |
| 66+ days ("habit formed") | 4 consecutive missed scheduled days |

- After **1** missed scheduled day the habit shows a **"streak at risk"** warning.
- Today is never counted as missed until the day is over.
- Missed days inside the tolerance do not add to the streak but do not reset it either.
- Exact algorithm and edge cases: spec 002 and [ADR 0006](../adr/0006-local-date-checkins-and-derived-streaks.md).

## F4. Metrics

- Overall performance: line chart of completion rate by week, month and year.
- Completion rate per habit.
- Current streak and best streak.
- Days completed per week.
- Grid of the last 6 weeks.
- Insights, e.g. "the habit you miss most on Mondays".

## F5. Garden agenda

- Monthly calendar where each day grows according to that day's completion rate:
  - no scheduled habits / nothing done: empty soil
  - some done: sprout
  - at least half done: leaves
  - all done: flower
- Thresholds are tunable constants (spec 004).
- Tapping a day shows which habits were done and missed.

## F6. Reminders

- Optional per-habit reminder time on scheduled days.
- Local notifications only. Inexact scheduling by default (Android 14+ restricts exact alarms).

## F7. Backup

- Android Auto Backup of the database file.
- Manual export to a JSON file and import from it (versioned format).

## F8. Onboarding

- 2–3 screens: the 1% idea, how streak + shield work, create the first habit, notification permission.

## Screens (from the design canvas)

1. **Today** (home): logo, habits list, daily progress ring, streaks, "+" button.
2. **Habit detail**: streak, record, shield, stats and charts.
3. **Agenda**: month as a garden.
4. **Metrics**: overall and per habit.
5. **New habit**: form.

Bottom navigation: Today · Agenda · Metrics.
