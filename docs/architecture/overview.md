# Architecture overview

## Goals

- Ship a fast, reliable **offline-first** Android app; reach iOS with the same code.
- Keep the core rules (streaks, shield, metrics) in **pure, heavily tested Dart**.
- Make the codebase predictable for LLM-assisted development: one obvious place for each kind of code.
- Be ready for cloud sync later without a rewrite.

## High-level view

```
┌──────────────────────── presentation ────────────────────────┐
│ Screens / widgets (Flutter). Watch Riverpod providers.       │
└──────────────────────────────┬───────────────────────────────┘
                               │ ref.watch / ref.read
┌──────────────────────── application ─────────────────────────┐
│ Riverpod notifiers & providers (use cases). Orchestrate      │
│ repositories + domain services. Expose UI-ready state.       │
└───────────────┬──────────────────────────────┬───────────────┘
                │                              │
┌────────── domain ───────────┐   ┌───────────── data ───────────────┐
│ Pure Dart: entities,        │◄──│ Drift tables, DAOs, mappers,      │
│ value objects (LocalDate),  │   │ repository implementations        │
│ StreakCalculator, metrics,  │   │ (implement domain interfaces)     │
│ repository interfaces       │   └──────────────┬────────────────────┘
└─────────────────────────────┘                  │
                                          SQLite (device)
```

Dependency direction: `presentation → application → domain ← data`. `domain` depends on nothing.

## Folder structure

```
lib/
  main.dart                      # bootstrap: ProviderScope, init DB, timezone, notifications
  app/
    app.dart                     # MaterialApp.router, theme, localization delegates
    router.dart                  # go_router config: /start, /onboarding, StatefulShellRoute (Today/Agenda/Metrics); settings, backup, about and licenses under /today/settings
    font_licenses.dart           # adds the OFL fonts (assets/fonts/OFL.txt) to Flutter's licenses list
    launch_screen.dart           # /start: paints the background until launchDestinationProvider picks Today or the onboarding
    theme/                       # tokens: colors, typography, spacing, HabloomColors extension
  core/
    db/                          # AppDatabase (Drift), migrations, connection
    settings/                    # app_settings table, AppSettingsDao, AppSettingsStore (device-local key/value)
    time/                        # Clock abstraction, LocalDate value object, date utils
    ids/                         # UUIDv7 generator
    widgets/                     # shared, design-system widgets (buttons, cards, ring); flower_geometry.dart is the pure-Dart flower shape the logo and every Android brand asset are built from
    utils/
  l10n/
    app_pt.arb                   # template, primary locale (pt-BR)
    app_en.arb                   # secondary locale (en-US)
  features/
    habits/
      domain/                    # Habit, Schedule, HabitRepository (abstract)
      data/                      # tables, HabitsDao, DriftHabitRepository, mappers
      application/               # habitsListProvider, HabitEditorNotifier, ...
      presentation/              # TodayScreen, HabitDetailScreen, HabitFormScreen, AgendaScreen, MetricsScreen, OnboardingScreen, widgets/
    checkins/                    # CheckIn entity, repository, toggle use case
    streaks/                     # StreakCalculator, ShieldLevel (domain only + providers)
    agenda/                      # garden calendar: domain (garden level, month grid, AgendaPage) + application (view state, page provider); the screen is in habits/presentation
    metrics/                     # aggregations and insights: domain (per-habit stats, grid, weekly series; cross-habit tallies, periods, summary, weekday insight) + application (selected period, board provider); the screen is in habits/presentation
    reminders/                   # local reminders: domain (LocalTime is in core/time; planner, reconciliation, ids, scheduler and permission interfaces) + data (plugin scheduler, payload, localized copy, permission gateway) + application (ReminderSync, ReminderActions, startup, background handler, permission controller); the form row is in habits/presentation
    backup/                      # JSON export/import (spec 007): domain (full-row records, document, codec, merge planner, store/files interfaces, background runner) + data (DriftBackupStore on core/db, file_picker gateway) + application (BackupController, providers) + presentation (BackupScreen, opened from Configurações)
    onboarding/                  # first-run flow (spec 008): domain (OnboardingStep, OnboardingProgress + codec, decideLaunch, OnboardingFlow) + application (OnboardingController, launchDestinationProvider); the screen is in habits/presentation
    settings/                    # Configurações and About (spec 009): domain (AppVersion, AppInfoSource, LinkOpener, privacyPolicyUrl) + data (package_info_plus, url_launcher) + application (appVersionProvider, privacyPolicyLauncherProvider) + presentation (SettingsScreen, AboutScreen, SettingsRow). core/settings is the key/value store, not this screen
test/                            # mirrors lib/ structure; test/android and test/store check the Android resources and the store listing as files
integration_test/
tool/
  check_arb_parity.dart          # CI: pt/en ARB keys match
  check_privacy_policy.dart      # release guide: the public policy pages pass (needs the network)
  brand/                         # `flutter test tool/brand`: Android vector drawables (pure builders from FlowerGeometry), legacy launcher PNGs, store icon, feature graphics
  store/                         # `flutter test tool/store`: the six store screenshots per language, from sample data
store/android/                   # Play listing (fastlane supply layout): <locale>/{title,short_description,full_description}.txt, images/, icon_512.png
assets/
  fonts/  icons/  illustrations/
```

The generators under `tool/brand` and `tool/store` are run by hand, never by `flutter test` or CI; their committed outputs are checked by normal tests (byte-for-byte for the vectors, sizes for the PNGs). The privacy policy is not in this repository: it is static HTML in the public `matheusm-luz/habloom-site` repository, served by GitHub Pages; this repository keeps only its URLs (`privacy_policy.dart`). See the [release guide](../release/android-release.md).

## Rules

1. `domain/` imports only `dart:*`, `core/time`, `core/ids` and `freezed_annotation`/`meta`. No Flutter, no Drift, no Riverpod.
2. `data/` maps Drift rows to domain entities. Drift classes never leave `data/`.
3. `application/` holds Riverpod providers. Repositories are exposed as providers so tests can override them.
4. `presentation/` only renders state and dispatches intents. No business rules in widgets.
5. Cross-feature use goes through `domain/` types or `application/` providers, never through another feature's `data/` or `presentation/`.
6. Time is injected: a `clockProvider` returns a `Clock`. Tests pin "today". Screens that show "today" watch `todayProvider` (`core/time/today_provider.dart`), which re-emits at each local midnight (`clockTicks` + `nextLocalMidnight`) and when the app resumes, so an app left open across midnight updates without a restart. Tests drive it with a `FakeClock`.
7. Derived values (streak, shield, garden level, metrics) are computed from check-ins by pure functions. If performance needs it, add a cache table later; the cache is rebuildable and never the source of truth.
8. Habit detail lives in `habits/`, not in a feature of its own: it reuses `HabitIconTile`, `AtRiskNotice` and the schedule helpers from `habits/presentation/`, which rule 5 keeps other features from importing (spec 003). Its per-habit metrics live in `metrics/domain/` and take plain inputs (start date, an `isScheduled` predicate, completed dates, today). `habits/domain` may import `metrics/domain`, never the other way, so cross-habit metrics (spec 005) must take per-habit inputs or live in `metrics/application/`.
   The Agenda screen follows the same rule (spec 004): `AgendaScreen` and its `widgets/garden_*`, `day_details_card.dart` and `flowered_days_banner.dart` live in `habits/presentation/`, because they reuse `HabitIconTile`, `CheckToggle`, `TodayEmptyState` and the date helpers. Its logic lives in `agenda/domain/` (`GardenLevel`, `monthGridCells`, `AgendaPage`; pure Dart, importing `habits/domain` and `checkins/domain`) and `agenda/application/` (`AgendaViewController`, `agendaPageProvider`). There is no `agenda/presentation/`. New habit, Habit detail and Edit habit are built by one router helper under both `/today` and `/agenda`, so each tab opens them in its own branch; Habit detail opens Edit under its own `matchedLocation`.
   The Metrics screen follows it too (spec 005): `MetricsScreen` and its `widgets/metrics_*` live in `habits/presentation/` (they reuse `StatTile`, `TodayEmptyState`, `HabitAccentColors` and the date helpers). The cross-habit math lives in `metrics/domain/` and takes per-habit inputs (`TrackedHabit`: id, a `countsOn` predicate, completed dates), never `Habit`: `completion_tally.dart`, `date_range.dart`, `metrics_period.dart`, `metrics_summary.dart`, `weekday_insight.dart`. `habits/domain/metrics_board.dart` maps each `Habit` to a `TrackedHabit`, adds streaks and pairs the results back with their `Habit`. `metrics/application/` holds `MetricsPeriodController` (keep-alive) and `metricsBoardProvider`. There is no `metrics/presentation/`. The habit routes helper is mounted under `/today`, `/agenda` and `/metrics`.
   Reminders follow it too (spec 006): `ReminderField` lives in `habits/presentation/widgets/`; the rules are pure functions in `reminders/domain/` (`planReminders`, `reconcileReminders`, `assignIds`) behind a `ReminderScheduler` interface implemented on `flutter_local_notifications` in `reminders/data/`. Nothing calls the scheduler per action: the keep-alive `ReminderSync` (watched by `HabloomApp`) listens to `habitsProvider`, `completedDatesProvider` and `todayProvider`, reads the habits and check-ins straight from the repositories, and reconciles after each change, serialised (a run in progress runs once more with the latest inputs). It waits for `localTimeZoneProvider` (`tz.local` set from the device) before its first plan, and on each resume refreshes the zone, re-reads the check-ins and reconciles. Pending notifications carry their zone in the payload, so a zone change reschedules them. "Marcar como feito" runs `notificationTapBackground` in the plugin's background isolate: a fresh `ProviderContainer` on the same database calls `ReminderActions.markDone`, then disposes. The database connection is opened with `shareAcrossIsolates: true` so the app's streams see that write; the resume re-read covers engines it cannot reach.
   The onboarding follows it too (spec 008): `OnboardingScreen` and its `widgets/onboarding_*` live in `habits/presentation/`, because the First habit step is `HabitFormScreen` in first-run mode (`HabitFormFirstRun`: plain callbacks, so `habits` never imports `onboarding`) and Welcome reuses `GardenTile`. `onboarding/` has `domain/` (pure: the launch rules in `decideLaunch`, the step order in `OnboardingFlow`, the `onboarding.progress` codec) and `application/` only; there is no `onboarding/presentation/`. The app starts at `/start` (`LaunchScreen`), which waits for `launchDestinationProvider`: it reads `reminderStartupProvider` (whether a notification launched the app; its first error counts as "no", since Riverpod retries a failed provider), the stored progress and `HabitRepository.hasAnyRow()`, then `go`es to `/today` or `/onboarding`. Both are top-level routes outside the shell, and every exit uses `go`, so back on Today closes the app. `OnboardingController` writes `onboarding.progress` before each state change, so a kill resumes at the last step shown.
9. `core/db/app_database.dart` is the one place allowed to import every feature's `data/` tables and DAOs, because Drift needs a single database class (ADR 0002). Nothing else in `core/` imports feature code. Likewise `app/theme/habit_accent_colors.dart` maps the habits domain enum `HabitAccent` to theme colors.
10. Backup (spec 007) works on **full rows**, tombstones included, which `HabitRepository` and `CheckInRepository` hide by contract. So `DriftBackupStore` (`backup/data/`) reads and writes the `habits` and `check_ins` tables through `AppDatabase` (`core/db`) and its generated `HabitRow` / `CheckInRow`, never through the habits or check-ins DAOs or `data/` folders. This keeps rule 5 literally and keeps tombstone access out of those repositories. It is the same kind of exception rule 9 grants `core/db`. Its domain reuses `HabitName` and `Schedule` from `habits/domain`. Encoding, parsing and merge planning run on another isolate (`backupRunnerProvider`, `Isolate.run`), because a 5-year backup is ~9 MB of JSON. The merge writes through the same database, so Drift's streams update Today, Habit detail, Agenda, Metrics and `ReminderSync` with no extra wiring.

## Data flow example: checking in a habit

1. User taps the check circle of a habit on Today → `CheckToggle` gives a light haptic and `TodayScreen` calls `ref.read(checkInActionsProvider.notifier).toggleToday(habit)`.
2. `CheckInActions` reads today from the clock at tap time, checks `CheckInWindow.canEdit`, and calls `CheckInRepository.toggle(habitId, LocalDate)` (`checkInRepositoryProvider`).
3. `DriftCheckInRepository` soft-deletes, restores or inserts the `check_ins` row in one transaction; the Drift `watch` stream emits.
4. `checkInsProvider` → `completedDatesProvider` (dates grouped by habit) → `todayBoardProvider`, which combines them with `todaySectionsProvider` and `todayProvider` into a `TodayBoard` (pure, `habits/domain`): `StreakCalculator` per scheduled habit and the day's `DailyProgress`.
5. The UI rebuilds: check circle, progress ring and headline, streak label, at-risk notice; `DailyProgressCard` plays the day-complete celebration when `DailyProgress.justCompleted`.

## Platform notes

- **Android:** minSdk 24, targetSdk = latest required by Play. Auto Backup enabled for the DB file. `POST_NOTIFICATIONS` requested at runtime (Android 13+) when a reminder is turned on; `MainActivity` exposes `app.habloom/notifications`: `canAskAgain` tells a denial that can be asked again from a permanent one; `hasRuntimePermission` (`SDK_INT >= 33`) tells whether there is a permission dialog at all, which decides whether the onboarding shows its Notifications step (spec 008). `RECEIVE_BOOT_COMPLETED` and the plugin's boot receiver re-register reminders after a reboot or app update. Exact alarms are not used: reminders are `inexactAllowWhileIdle`. The notification icon `ic_stat_habloom` is kept in release builds by `res/raw/keep.xml`.
- **Android release (spec 009):** application id and namespace `app.habloom` (final after the first Play upload; the iOS bundle id is unchanged until Phase 2). `android/app/build.gradle.kts` signs release builds with the upload key from the git-ignored `android/key.properties`, never with the debug key; without that file a `gradle.taskGraph.whenReady` check fails every release task with a pointer to the [release guide](../release/android-release.md). Play App Signing holds the app signing key.
- **Launcher icon and launch screen (spec 009):** an adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml`: `primary` background, flower foreground, monochrome layer for themed icons) plus legacy PNG mipmaps for API 24–25; no round icon. Before Android 12 the launch window is a `layer-list` of `habloom_background` and the flower on a green circle; on Android 12+ `values-v31` sets the framework splash attributes (no `core-splashscreen`). `NormalTheme` paints `habloom_background`, so nothing flashes white before Flutter's first frame. There is no `values-night`: the app has no dark mode. `res/values/colors.xml` must equal `AppColors.background` / `AppColors.primary` (tested). The foreground, monochrome, launch flower and notification icon are generated from `FlowerGeometry`, so they cannot drift from the in-app logo. `<queries>` declares `VIEW` + `https` so About can open the policy on Android 11+.
- **iOS (later):** same code. Needs notification permission, App Store assets, Apple sign-in when accounts arrive.

## Related

- [Data model](data-model.md) · [Tech stack](tech-stack.md) · [Testing](testing.md) · [ADRs](../adr/)
