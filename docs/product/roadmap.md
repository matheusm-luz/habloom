# Roadmap

Each MVP item is one spec in [docs/specs/](../specs/). Order matters: later specs build on earlier ones.

## Phase 0: Foundations

- [x] Architecture and stack decisions (ADRs 0001–0007)
- [x] Documentation and SDD workflow
- [x] **000-project-setup**: Flutter scaffold, lints, theme tokens, fonts, l10n, router shell with bottom nav, Drift bootstrap, CI

## Phase 1: MVP (Android)

| Spec | Scope | Depends on |
|---|---|---|
| 001-habits-and-today | Habit entity + DB tables, create/edit/archive habit (New habit screen), Today list | 000 |
| 002-checkins-streaks-shield | Check-in toggle, streak + shield engine (pure Dart), at-risk state, progress ring | 001 |
| 003-habit-detail | Detail screen: streak, best, shield, per-habit stats and charts | 002 |
| 004-agenda-garden | Monthly garden calendar, day details card | 002 |
| 005-metrics | Overall chart (week/month/year), trend and check-ins, per-habit rates, weekday insight (the 6-week grid is per habit, in 003) | 002 |
| 006-reminders | Local notifications per habit, permissions | 001 |
| 007-backup | Auto Backup config, JSON export/import | 002 |
| 008-onboarding | First-run flow | 001, 006 |
| 009-release-android | App icon, splash, Settings and About, signing, Play Store listing assets (pt-BR/en), release guide | all |
| 010-play-internal-testing | Upload key and release-signed device check, public privacy policy, Play Console listing and app content, 1.0.0 on the internal testing track, first update | 009 |

## Phase 2: Growth

- Accounts (Google / Apple sign-in) + cloud backup and sync with Supabase.
- iOS release (App Store).
- Home screen widgets (`home_widget`).
- Habit templates, quantity/timer habits.
- Analytics / crash reporting (privacy-friendly; ADR needed).
