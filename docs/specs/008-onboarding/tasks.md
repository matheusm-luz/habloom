# 008. Onboarding: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/008-onboarding`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. Two deviations, as in spec 007: the ARB keys (T7) come before the application and presentation layers, because no widget may use a string literal (AGENTS.md rule 9), and the l10n task near the end (T24) is the en-US check. The app-level launch tests (T21, T22) come after the screens because they drive the whole app through `pumpHabloomApp`. There are no goldens (the screens reuse theme tokens, `GardenTile` and stroke icons); the accessibility task (T23) and the manual device check (T25) take their place. T25 also covers what no host test can prove: the real Android 13 permission dialog, Android 12 behaviour, a notification launch and an Auto Backup restore.

No schema change: the database stays at v5 and there is no migration task.

## Domain (pure Dart, test first)

- [x] T1. `OnboardingStep` and `OnboardingProgress` codec
  - Do: write `test/features/onboarding/domain/onboarding_progress_test.dart` first (table): `OnboardingStep` keys are stable (`welcome`, `streakShield`, `firstHabit`, `notifications`); `OnboardingProgressCodec.settingsKey == 'onboarding.progress'`; encode `done` → `{"status":"done"}`; encode `inProgress(streakShield, permissionRequested: true)` → `{"status":"inProgress","step":"streakShield","permissionRequested":true}`; `decode(encode(x)) == x` for every step × `permissionRequested`; `null`, `''`, `'not json'`, `'[]'`, `{}`, unknown `status`, unknown `step`, `step` missing, `permissionRequested` not a bool → `notStarted`; missing `permissionRequested` → `false`; unknown extra fields ignored. Implement `lib/features/onboarding/domain/onboarding_step.dart` and `onboarding_progress.dart` (sealed `OnboardingProgress`: `notStarted`, `inProgress(step, permissionRequested)`, `done`; `dart:convert` only).
  - Verify: `flutter test test/features/onboarding/domain/onboarding_progress_test.dart` passes.

- [x] T2. `decideLaunch` (AC1, AC2, AC3, AC12, AC13, rule part)
  - Do: write `test/features/onboarding/domain/launch_decision_test.dart` first (table: every progress × `hasAnyHabitRow` × `launchedFromNotification`): notification launch → `today` for every progress (state unchanged); `done` → `today` with or without rows (AC3, AC12); `inProgress(step)` → `onboarding(step)` with or without rows, for each step; `notStarted` + rows → `todayMarkDone` (AC2); `notStarted` + no rows → `onboarding(welcome)` (AC1). Implement `lib/features/onboarding/domain/launch_decision.dart` (`LaunchDecision`, `decideLaunch({progress, hasAnyHabitRow, launchedFromNotification})`).
  - Verify: `flutter test test/features/onboarding/domain/launch_decision_test.dart` passes.

- [x] T3. `OnboardingFlow` (AC9, AC15, rule part)
  - Do: write `test/features/onboarding/domain/onboarding_flow_test.dart` first (tables): `notificationsStepApplies` is `true` only for `hasRuntimePermission && access != granted && !permissionRequested` (every combination of the three inputs and each `NotificationAccess` value); `steps(true)` has 4 entries, `steps(false)` 3 (no `notifications`); `next`: welcome → streakShield → firstHabit → notifications (when shown) → `null`, and firstHabit → `null` when not shown; `previous`: streakShield → welcome, firstHabit → streakShield, welcome → `null`; `position(streakShield, true) == (2, 4)`, `position(firstHabit, false) == (3, 3)`, `position(notifications, true) == (4, 4)`. Implement `lib/features/onboarding/domain/onboarding_flow.dart`.
  - Verify: `flutter test test/features/onboarding/domain/onboarding_flow_test.dart` passes.

- [x] T4. Domain contracts: `hasAnyRow` and `hasRuntimePermission`
  - Do: add `Future<bool> hasAnyRow()` to `lib/features/habits/domain/habit_repository.dart` and `Future<bool> hasRuntimePermission()` to `NotificationAccessGateway` in `lib/features/reminders/domain/notification_access.dart`. Extend the fakes first in `test/helpers/fake_reminders_test.dart`: `FakeNotificationAccessGateway.runtimePermission` (default `true`) is returned by `hasRuntimePermission()`; `requestCount` counts `request()` calls. Update `test/helpers/fake_reminders.dart` and any in-test `HabitRepository` fakes so the suite compiles (stubs only; the Drift side is T5).
  - Verify: `flutter test test/helpers/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|/data/|/application/|/presentation/" lib/features/onboarding/domain` finds nothing.

## Data

- [x] T5. `HabitsDao.hasAnyRow` and `DriftHabitRepository.hasAnyRow` (AC2, data part)
  - Do: extend `test/features/habits/data/habits_dao_test.dart` and `drift_habit_repository_test.dart` first (in-memory DB): empty DB → `false`; one active habit → `true`; only an archived habit → `true`; only a soft-deleted habit → `true`. Implement `hasAnyRow` in `lib/features/habits/data/habits_dao.dart` (`SELECT 1 … LIMIT 1` without the `deleted_at` filter) and `drift_habit_repository.dart`.
  - Verify: `flutter test test/features/habits/data/` passes.

- [x] T6. `hasRuntimePermission` over the platform channel (AC9, data part)
  - Do: extend `test/features/reminders/data/platform_notification_access_test.dart` first with a mocked `app.habloom/notifications` channel: method `hasRuntimePermission` returning `true` → `true`, `false` → `false`; a `PlatformException` or `MissingPluginException` → `false`. Implement it in `lib/features/reminders/data/platform_notification_access.dart`. In `android/app/src/main/kotlin/app/habloom/habloom/MainActivity.kt` add `"hasRuntimePermission" -> result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU)`.
  - Verify: `flutter test test/features/reminders/data/platform_notification_access_test.dart` passes; `flutter build apk --debug` exits 0.

## Strings (before application and presentation)

- [x] T7. ARB keys (AC15, AC16, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: `onboardingStepLabel(2, 4)` → "Passo 2 de 4" / "Step 2 of 4"; `onboardingStepLabel(3, 3)` → "Passo 3 de 3"; `onboardingWelcomeTitle` → "1% melhor a cada dia" / "1% better every day" (the `%` survives ICU). Add every key from plan › l10n keys to `lib/l10n/app_pt.arb` (with `@key` descriptions, `int` placeholders `step` and `total`) and `app_en.arb`. Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Application

- [x] T8. `reminderStartup` reports a notification launch (AC13, application part)
  - Do: write `test/features/reminders/application/reminder_startup_test.dart` first (`FakeNotificationsPlugin`): `launchDetails` with `didNotificationLaunchApp: true` → the provider resolves to `true` and the tap is still handled (Today request / check-in action as before); no launch details or `false` → `false`. Change `lib/features/reminders/application/reminder_startup.dart` to return `Future<bool>`; update its callers. Run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test test/features/reminders/` passes.

- [x] T9. Test helpers seed onboarding state
  - Do: add `onboarding` to `pumpHabloomApp` in `test/helpers/pump_app.dart` (and the container helper in `provider_helpers.dart`): default `OnboardingProgress.done` writes `onboarding.progress` before the first frame; `null` leaves the key unset; any other progress seeds that value. Default `FakeNotificationAccessGateway` in the overrides. No production code changes yet beyond what T1–T8 added.
  - Verify: `flutter test` passes (whole suite; existing app tests still open Today).

- [x] T10. `OnboardingController`: start, resume and navigation (AC4, AC5, AC11, application part)
  - Do: write `test/features/onboarding/application/onboarding_controller_test.dart` first (in-memory DB, `FakeClock`, `FakeNotificationAccessGateway` runtime permission on, access `blocked`): build from a seeded `inProgress(step)` → state at that step with `position` / `total` 4; `next()` from welcome → streakShield and the key reads `inProgress(streakShield)`; `back()` → welcome; `skip()` → key `done`, `finished`, `requestCount == 0`; each method writes the key **before** the state changes (assert via a store fake that records writes in order with the state seen at write time); the state is `freezed` `OnboardingViewState` (`step`, `showNotifications`, `position`, `total`, `finished`). Implement `lib/features/onboarding/application/onboarding_controller.dart` (keepAlive) with `next`, `back`, `skip`. Run build_runner.
  - Verify: `flutter test test/features/onboarding/application/onboarding_controller_test.dart` passes.

- [x] T11. `OnboardingController`: first habit and notifications (AC6, AC7, AC8, AC9, AC11, application part)
  - Do: extend `onboarding_controller_test.dart` first: `habitSaved()` and `skipHabit()` → `notifications` when the step applies, else key `done` and `finished`; `permissionRequestedInForm()` → key keeps the step with `permissionRequested: true`, `showNotifications` false, `total` 4 → 3; access becoming `granted` (through `notificationAccessControllerProvider`) also drops it to 3; `runtimePermission: false` → `total` 3 from the start; `allowNotifications()` → `requestCount == 1`, then `done` and `finished` for a `granted` and for a `denied` answer, and for a `request()` that throws; `declineNotifications()` → `requestCount == 0`, `done`, `finished`; resume at `inProgress(notifications)` with access `granted` (or `permissionRequested: true`) → key `done` and `finished` at once; resume at `firstHabit` keeps that step.
  - Verify: `flutter test test/features/onboarding/application/onboarding_controller_test.dart` passes.

- [x] T12. `launchDestinationProvider` (AC1, AC2, AC3, AC12, AC13, application part)
  - Do: write `test/features/onboarding/application/launch_destination_test.dart` first (in-memory DB, `FakeNotificationsPlugin`): no key, no habits → `onboarding` and key `inProgress(welcome)`; no key with an active / archived / soft-deleted habit → `today` and key `done`; `done` and no habits → `today`, key unchanged; `inProgress(firstHabit)` → `onboarding`, key unchanged; notification launch with no key → `today`, key still unset; `reminderStartup` throwing → treated as not from a notification; with `FakeNotificationsPlugin.launchGate` pending the provider stays loading. Implement `lib/features/onboarding/application/launch_destination.dart` (keepAlive, `LaunchDestination`). Run build_runner.
  - Verify: `flutter test test/features/onboarding/application/launch_destination_test.dart` passes.

- [x] T13. Export and import leave onboarding alone (AC14)
  - Do: extend `test/features/backup/application/backup_controller_test.dart` first: with `onboarding.progress` set to `inProgress(firstHabit)`, the exported JSON contains no `onboarding` text anywhere and `settings` is `{}`; importing a sample file leaves the key's value unchanged; the same with `done`. Change code only if a test fails.
  - Verify: `flutter test test/features/backup/application/backup_controller_test.dart` passes.

## App and router

- [x] T14. `/start` launch screen and `/onboarding` route (AC10, routing part)
  - Do: extend `test/app/router_test.dart` first: `AppRoutes.start == '/start'` is the `initialLocation`; `/start` and `/onboarding` are top-level, outside the `StatefulShellRoute` (no bottom bar); with the destination resolved to `today` the router ends with a single match `/today`, to `onboarding` a single match `/onboarding`; while loading, `LaunchScreen` paints only the theme background (no text, no semantics). Implement `lib/app/launch_screen.dart` and the routes in `lib/app/router.dart`; temporarily point `/onboarding` at a placeholder until T20.
  - Verify: `flutter test test/app/` passes.

## Presentation

- [x] T15. `OnboardingStepDots` (AC15)
  - Do: write `test/features/habits/presentation/widgets/onboarding_step_dots_test.dart` first: `(2, 4)` → 4 dots, the second highlighted with theme `primary`, others with the muted token; one semantics node labelled "Passo 2 de 4" with no child nodes; `(2, 3)` → "Passo 2 de 3". Implement `lib/features/habits/presentation/widgets/onboarding_step_dots.dart` (tokens from `lib/app/theme/`).
  - Verify: `flutter test test/features/habits/presentation/widgets/onboarding_step_dots_test.dart` passes.

- [x] T16. Onboarding illustrations (AC17, semantics part)
  - Do: write `test/features/habits/presentation/widgets/onboarding_illustrations_test.dart` first: garden row renders four `GardenTile`s (soil, sprout, leaves, flower); streak illustration renders `FlameIcon` and `LucideIcons.shield`; notifications illustration renders `LucideIcons.bell`; none of them adds a semantics node. Implement `lib/features/habits/presentation/widgets/onboarding_illustrations.dart` (`ExcludeSemantics`, colors from `HabloomColors`).
  - Verify: `flutter test test/features/habits/presentation/widgets/onboarding_illustrations_test.dart` passes.

- [x] T17. `OnboardingIntroPage` layout (AC17, layout part)
  - Do: write `test/features/habits/presentation/widgets/onboarding_intro_page_test.dart` first: top bar with dots and an optional "Pular" `TextButton` (absent when `onSkip` is null); illustration, title (semantics `header: true`) and body in a scroll view; primary and secondary buttons pinned at the bottom inside `SafeArea`; at 360 × 640 dp with `TextScaler.linear(2.0)` no overflow exception, both buttons visible without scrolling, the body reachable by scrolling; every button ≥ 48 dp. Implement `lib/features/habits/presentation/widgets/onboarding_intro_page.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/onboarding_intro_page_test.dart` passes.

- [x] T18. `HabitFormScreen` first-run mode (AC6, AC7, AC9, form part)
  - Do: extend `test/features/habits/presentation/habit_form_screen_test.dart` first (first-run group): title "Seu primeiro hábito"; the header widget (dots) shows; "Pular por agora" `TextButton` (≥ 48 dp) replaces the close button and calls `onSkip`; saving a valid habit creates it with `startDate == clock.today()` and calls `onSaved` without popping; back on a clean form calls `onBack`; back on a dirty form shows the discard dialog, "Descartar" calls `onBack`, "Continuar editando" stays; `onPermissionRequested` fires right before the request when the reminder switch is turned on while not granted and when the hint's "Permitir" is tapped, and not when access is already granted. Normal-mode tests stay green unchanged. Add `lib/features/habits/presentation/habit_form_first_run.dart` and the optional `firstRun` parameter in `habit_form_screen.dart`.
  - Verify: `flutter test test/features/habits/presentation/habit_form_screen_test.dart` passes.

- [x] T19. `OnboardingScreen`: Welcome and Streak and shield (AC4, AC5, AC15)
  - Do: write `test/features/habits/presentation/onboarding_screen_test.dart` first (seeded `inProgress(welcome)`, router with `/today`): Welcome shows the garden row, "1% melhor a cada dia", its body, "Começar", "Pular" and the label "Passo 1 de 4"; "Começar" → Streak and shield ("Sua sequência cresce com você", "Continuar", "Passo 2 de 4") and key `inProgress(streakShield)`; system back → Welcome and key follows (AC4); "Pular" on each of the two steps → Today, key `done`, `requestCount == 0` (AC5). Implement `lib/features/habits/presentation/onboarding_screen.dart` (`AnimatedSwitcher`, `PopScope`, `ref.listen` on `finished` → `context.go(AppRoutes.today)`) for these two steps.
  - Verify: `flutter test test/features/habits/presentation/onboarding_screen_test.dart` passes.

- [x] T20. `OnboardingScreen`: First habit and Notifications (AC6, AC7, AC8, AC9, AC15)
  - Do: extend `onboarding_screen_test.dart` first: "Continuar" → the form in first-run mode with "Passo 3 de 4"; back from the form → Streak and shield; fill and save → one habit with `startDate == clock.today()`, then Notifications ("Quer um lembrete?", bell, "Passo 4 de 4") (AC6); "Pular por agora" → no habit, Notifications (AC7); "Permitir notificações" → `requestCount == 1`, Today for a `granted` and for a `denied` answer; "Agora não" → `requestCount == 0`, Today (AC8); access `granted` → "Passo 3 de 3" and save → Today; `runtimePermission: false` → 3 dots; turning the reminder on in the form → request made, dots 4 → 3, save → Today (AC9); on Notifications, system back closes the screen with the progress kept (plan › Risks). Wire both steps and point `/onboarding` at `OnboardingScreen` in `lib/app/router.dart`.
  - Verify: `flutter test test/features/habits/presentation/onboarding_screen_test.dart test/app/router_test.dart` passes.

## App-level flows

- [x] T21. Launch decisions through the whole app (AC1, AC2, AC3, AC10, AC12)
  - Do: write `test/app/onboarding_launch_test.dart` first (`pumpHabloomApp`): `onboarding: null`, empty DB → Welcome, key `inProgress(welcome)` (AC1); `null` with one active, one archived and one soft-deleted habit (three cases) → Today, key `done` (AC2); `done`, no habits → Today empty state (AC3); `done`, every habit soft-deleted → Today (AC12); finish the flow and, separately, skip it → `handlePopRoute()` returns `false` and the router has a single match `/today` (AC10).
  - Verify: `flutter test test/app/onboarding_launch_test.dart` passes.

- [x] T22. Resume and notification launches (AC11, AC13)
  - Do: extend `onboarding_launch_test.dart` first: seeded `inProgress(streakShield)` → Streak and shield; `inProgress(firstHabit)` → empty New habit form in first-run mode (type a name, dispose, pump again → form empty, no habit, key unchanged); `inProgress(notifications)` with access `blocked` and runtime permission → Notifications; with access `granted` → Today and key `done` (AC11); empty DB with `FakeNotificationsPlugin.launchDetails` `didNotificationLaunchApp: true` → Today, key still unset; a tap response delivered while on Streak and shield → Today, key still `inProgress(streakShield)`, next normal start resumes there (AC13).
  - Verify: `flutter test test/app/onboarding_launch_test.dart` passes.

- [x] T23. Accessibility (AC15, AC17)
  - Do: write `test/features/habits/presentation/onboarding_accessibility_test.dart` first: for each of the four steps (and the form in first-run mode) at 360 × 640 dp and at 412 dp, with text scale 1.0 and `TextScaler.linear(2.0)`: no overflow, primary and secondary actions reachable; `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`; the dots announce "Passo N de M" with the right M; illustrations have no semantics nodes; titles are headers. Fix widgets if any check fails.
  - Verify: `flutter test test/features/habits/presentation/onboarding_accessibility_test.dart` passes.

## l10n

- [x] T24. en-US copy (AC16)
  - Do: add en-US smoke tests (device locale `en_US`) to `onboarding_screen_test.dart`: "1% better every day", "Get started", "Skip", "Your streak grows with you", "Continue", "Step 2 of 4", "Your first habit", "Skip for now", "Want a reminder?", "Allow notifications", "Not now". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/app lib/core/widgets` finds no string literals; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart' --glob '!**/domain/**'` finds nothing; `rg "DateTime\.now\(\)" lib --glob '!lib/core/time/**'` finds nothing.

## Manual check (in place of goldens / integration)

- [x] T25. Device check (AC1, AC2, AC8, AC9, AC10, AC11, AC13, AC17)
  - Do: on an Android 13+ emulator (`flutter run --release`): fresh install → Welcome (AC1); walk the flow, create a habit, "Permitir notificações" → system dialog, deny → Today; back closes the app (AC10); reinstall, turn the reminder on inside the form → dialog there, no Notifications step, 3 dots (AC9); reinstall, leave on Streak and shield (home, swipe away) → reopen resumes there (AC11); reinstall with a pending reminder from a restored state, tap a notification → Today, never onboarding (AC13); install the spec 007 build, create a habit, upgrade to this build → Today, no onboarding (AC2); Auto Backup restore (`adb shell bmgr backupnow app.habloom.habloom`, uninstall, reinstall) → Today. On an Android 12 emulator: no Notifications step, 3 dots (AC9). TalkBack reads "Passo N de M", skips illustrations; largest system font at a small screen → buttons reachable (AC17); no emoji.
  - Verify: findings noted in the PR description, and any fixes made with tests.

## Docs and final

- [x] T26. Docs
  - Do: `docs/architecture/data-model.md`: `onboarding.progress` row in the `app_settings` keys table (value format, device-local, not exported, travels with Auto Backup); "Planned keys" loses "onboarding done". `docs/architecture/overview.md`: `onboarding/` with domain and application only and its screen in `habits/presentation/` under rule 8; the `/start` launch route; `hasRuntimePermission` on the `app.habloom/notifications` channel in Platform notes. `docs/specs/README.md`: spec 008 status → In progress. Update `plan.md` where the implementation deviated (including the back-on-Notifications decision).
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T27. Final: run `/verify 008`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and `flutter build apk --release`, and paste the output. Walk through AC1–AC17 against the tests above and the T25 device check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 008` report with real command outputs; every AC ticked.
