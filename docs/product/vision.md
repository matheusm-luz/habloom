# Product vision

## Pitch

Habloom helps people become **1% better every day** by building good habits and recording, every day, whether they kept each one. Progress is shown as something that grows: a streak flame, a shield that strengthens as the habit matures, and a monthly garden that blooms as days are completed.

## Target user

Brazilian Portuguese speakers (primary market) who want a simple, warm, offline-friendly habit tracker without accounts or ads in the way. English is the secondary language.

## Principles

1. **Daily check-in in seconds.** Opening the app and marking today's habits must take a couple of taps.
2. **Forgiving, not punishing.** The shield rule tolerates occasional misses, and tolerance grows with consistency.
3. **Growth metaphor.** Gardens, sprouts, leaves and flowers. Warm, light and welcoming visuals.
4. **Private and local-first.** Data stays on the device. No account required.
5. **Honest metrics.** Show real progress and useful insights. Avoid vanity numbers.

## MVP scope

- Create, edit, archive habits (name, icon, frequency: daily or specific weekdays, optional reminder).
- Today screen: list of today's habits, daily progress ring, streak per habit, check-in toggle.
- Streak with flame icon and the shield rule; "streak at risk" warning.
- Habit detail: current streak, best streak, shield level, stats and charts.
- Agenda: monthly garden calendar; tap a day to see what was done.
- Metrics: overall performance (week / month / year line chart), completion rate per habit, days completed per week, last 6 weeks grid, insights.
- Local reminders (notifications).
- Backup: Android Auto Backup + manual JSON export/import.
- Languages: pt-BR (primary), en-US.
- Onboarding (short).

## Out of scope for MVP

- Accounts, login, cloud sync (Phase 2, see [ADR 0005](../adr/0005-no-auth-in-mvp-supabase-later.md)).
- iOS release (the codebase is ready; release is a later decision).
- Home screen widgets, social features, habit templates marketplace, quantity/timer habits.

## Open items

- Confirm the name "Habloom" in Play Store, App Store, INPI/USPTO and domain (e.g. `habloom.app`).
- Final logo and app icon.
