# 008. Onboarding: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Done

## Approach

A new `features/onboarding/` with **domain** and **application** layers only; its screen lives in `habits/presentation/`, the same placement Habit detail, Agenda and Metrics use (overview.md rule 8), because it reuses `HabitFormScreen` and the garden tiles (`GardenTile`), which rule 4 keeps other features from importing. No schema change: the state is one key in the existing `app_settings` table (spec 007).

1. **Domain (pure Dart).**
   - `OnboardingStep` (`welcome`, `streakShield`, `firstHabit`, `notifications`) and `OnboardingProgress` (sealed: `notStarted`, `inProgress(step, permissionRequested)`, `done`), with `OnboardingProgressCodec` to and from the JSON stored under `onboarding.progress`. A missing or malformed value reads as `notStarted`.
   - `decideLaunch({progress, hasAnyHabitRow, launchedFromNotification}) → LaunchDecision` (`today`, `todayMarkDone`, `onboarding(step)`), the "When the onboarding shows" rules as one pure function:
     - launched from a notification → `today` (state unchanged);
     - `done` → `today`;
     - `inProgress(step)` → `onboarding(step)` (a habit created in step 3 does not end it);
     - `notStarted` with any habit row → `todayMarkDone`;
     - `notStarted` with no rows → `onboarding(welcome)`.
   - `OnboardingFlow`: `notificationsStepApplies({hasRuntimePermission, access, permissionRequested})` (Android 13+, not granted, not requested in the form); `steps(showNotifications)` (3 or 4); `next(step, showNotifications)` (the following step, or `null` = finished); `previous(step)`; `position(step, showNotifications)` → (n, m) for the dots.
2. **Application.**
   - `OnboardingController` (keepAlive `AsyncNotifier<OnboardingViewState>`) reads and writes `onboarding.progress` through `AppSettingsStore` (core). Every transition is written **before** the state changes, so leaving the app at any point resumes at the last step shown (AC11). It watches `notificationAccessControllerProvider` and `notificationAccessGatewayProvider.hasRuntimePermission()` to compute `showNotifications`, so the dots go from 4 to 3 as soon as the form asks for the permission.
   - `launchDestinationProvider` (keepAlive `Future<LaunchDestination>`) runs once at start: it waits for `reminderStartupProvider` (which now reports whether a notification launched the app), reads the progress and `HabitRepository.hasAnyRow()`, calls `decideLaunch`, writes `done` for `todayMarkDone` and `inProgress(welcome)` when starting, and returns the route.
3. **App / router.** `initialLocation` becomes `/start`, a `LaunchScreen` (`app/launch_screen.dart`) that paints the background only (a local read takes milliseconds; the Android splash covers most of it) and calls `context.go(destination)` once the provider resolves. `/onboarding` is a top-level `GoRoute` outside the shell (no bottom bar). Every exit from the flow uses `context.go(AppRoutes.today)`, which replaces the whole stack, so back on Today closes the app (AC10). The existing notification listener (`openTodayRequests` → `go(today)`) also covers a tap while the onboarding is open: Today opens, the progress stays and the flow resumes on the next normal start (AC13).
4. **Presentation.** `OnboardingScreen` watches `onboardingControllerProvider` and shows the current step in an `AnimatedSwitcher` (a standard fade-through; no other animation). `PopScope`:
   - Welcome: back closes the app (progress kept: Welcome next time).
   - Streak and shield: back → `controller.back()` (Welcome).
   - First habit: handled by the form (below).
   - Notifications: back closes the app, progress kept (resumes there if its conditions still hold). Going back into a form whose habit was already saved would be confusing; the spec does not cover this case, see Risks.
   When the state becomes finished, a `ref.listen` calls `context.go(AppRoutes.today)`.
5. **First habit = `HabitFormScreen` with a `HabitFormFirstRun` config** (new, in `habits/presentation/`, plain callbacks, so `habits` never imports `onboarding`): `header` (the dots), `onSaved`, `onSkip`, `onBack`, `onPermissionRequested`. With it the form:
   - shows "Seu primeiro hábito" and replaces the X button with a "Pular por agora" `TextButton` (48 dp);
   - creates the habit as usual (`HabitEditorController.save`, start date = `clock.today()`), then calls `onSaved` instead of popping;
   - `PopScope(canPop: false)`: back on a dirty form shows the existing discard dialog, and discarding (or back on a clean form) calls `onBack` (→ Streak and shield) instead of `Navigator.pop`;
   - calls `onPermissionRequested` right before each `NotificationAccessController.request()` it makes (switch turned on while not granted, or the hint's "Permitir"), and the controller stores `permissionRequested: true`.
   The editor provider is auto-dispose, so returning to step 3 or resuming always shows an empty form (AC11).

Detecting "Android 13+": today's gateway cannot tell a fresh Android 13 install from a blocked permission. `shouldShowRequestPermissionRationale` is `false` before the first request, so `current()` returns `blocked`. The plan adds `hasRuntimePermission()` to `NotificationAccessGateway`, answered by a new `hasRuntimePermission` method on the `app.habloom/notifications` channel (`SDK_INT >= 33`). The Notifications step shows when `hasRuntimePermission && access != granted && !permissionRequested`. "Permitir notificações" calls `NotificationAccessController.request()`; whatever it returns, the flow ends.

Marking done: `skip()` (Pular on Welcome or Streak and shield), finishing (the step after First habit is `null`, or Notifications "Permitir" / "Agora não"), and `launchDestinationProvider` for `todayMarkDone`. On resume at Notifications whose conditions no longer hold, the controller writes `done` and finishes at once (AC11).

## Data model changes

- **No schema change** (stays v5) and no migration.
- New `app_settings` key, device-local:

  | Key | Value | Since |
  |---|---|---|
  | `onboarding.progress` | JSON object: `{"status":"inProgress","step":"welcome"\|"streakShield"\|"firstHabit"\|"notifications","permissionRequested":false}` or `{"status":"done"}`. Missing or malformed = not started. Not exported (spec 007 never exports `app_settings`); travels with Android Auto Backup in the same database file. | v5 (spec 008) |

- `HabitRepository.hasAnyRow()` (new): whether `habits` has any row, soft-deleted included (`HabitsDao.hasAnyRow`: `SELECT 1 … LIMIT 1` without the `deleted_at` filter). It is a yes/no question, so it does not expose tombstones to callers.
- Export format: unchanged (AC14).
- Docs: `data-model.md` (key row; "Planned keys" loses "onboarding done"); `overview.md` (onboarding layers and screen placement under rule 8; `/start` launch route; `hasRuntimePermission` on the channel in Platform notes).

## Files

| Layer | File | Change |
|---|---|---|
| domain | `lib/features/onboarding/domain/onboarding_step.dart` | new: `OnboardingStep` enum with stable `key`s |
| domain | `lib/features/onboarding/domain/onboarding_progress.dart` | new: sealed `OnboardingProgress`, `OnboardingProgressCodec` (`settingsKey = 'onboarding.progress'`) |
| domain | `lib/features/onboarding/domain/launch_decision.dart` | new: `LaunchDecision`, `decideLaunch(...)` |
| domain | `lib/features/onboarding/domain/onboarding_flow.dart` | new: `notificationsStepApplies`, `steps`, `next`, `previous`, `position` |
| domain | `lib/features/habits/domain/habit_repository.dart` | modify: `Future<bool> hasAnyRow()` |
| domain | `lib/features/reminders/domain/notification_access.dart` | modify: `Future<bool> hasRuntimePermission()` on the gateway |
| data | `lib/features/habits/data/habits_dao.dart`, `drift_habit_repository.dart` | modify: `hasAnyRow` |
| data | `lib/features/reminders/data/platform_notification_access.dart` | modify: `hasRuntimePermission` over the channel; `false` on a platform error (then the step is skipped, the safe side) |
| android | `android/app/src/main/kotlin/.../MainActivity.kt` | modify: `"hasRuntimePermission" -> SDK_INT >= TIRAMISU` |
| application | `lib/features/reminders/application/reminder_startup.dart` | modify: returns `Future<bool>` (whether a notification launched the app) instead of `Future<void>`; still handles the tap |
| application | `lib/features/onboarding/application/onboarding_controller.dart` | new: `OnboardingController`, `OnboardingViewState` (freezed: `step`, `showNotifications`, `position`, `total`, `finished`) |
| application | `lib/features/onboarding/application/launch_destination.dart` | new: `launchDestinationProvider`, `LaunchDestination` (`today` / `onboarding`) |
| app | `lib/app/router.dart` | modify: `AppRoutes.start = '/start'`, `AppRoutes.onboarding = '/onboarding'`; `initialLocation: AppRoutes.start`; both routes top-level, outside the shell |
| app | `lib/app/launch_screen.dart` | new: background-only screen; `ref.listen(launchDestinationProvider)` → `context.go` |
| presentation | `lib/features/habits/presentation/onboarding_screen.dart` | new: step switcher, `PopScope`, finish → Today |
| presentation | `lib/features/habits/presentation/widgets/onboarding_intro_page.dart` | new: shared layout for Welcome, Streak and shield, Notifications: top bar with dots and optional "Pular", scrollable illustration + title (`header: true`) + body, buttons pinned at the bottom in `SafeArea` |
| presentation | `lib/features/habits/presentation/widgets/onboarding_step_dots.dart` | new: dots; `Semantics(label: onboardingStepLabel(n, m))`, children excluded |
| presentation | `lib/features/habits/presentation/widgets/onboarding_illustrations.dart` | new: garden row (`GardenTile` × 4 levels), flame (`FlameIcon`) + `LucideIcons.shield`, `LucideIcons.bell`; all in `ExcludeSemantics`; colors from `HabloomColors` |
| presentation | `lib/features/habits/presentation/habit_form_screen.dart` | modify: optional `HabitFormFirstRun? firstRun` (see Approach 5) |
| presentation | `lib/features/habits/presentation/habit_form_first_run.dart` | new: `HabitFormFirstRun` (header widget + callbacks) |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys below |
| test helpers | `test/helpers/pump_app.dart`, `fake_reminders.dart` | modify: `pumpHabloomApp(onboarding: OnboardingProgress.done)` by default (seeds the key, so existing app tests still open Today); `FakeNotificationAccessGateway.runtimePermission` (default `true`) and `requestCount` |
| docs | `docs/architecture/{data-model,overview}.md` | modify (see Data model changes) |

### l10n keys

| Key | pt-BR | en-US |
|---|---|---|
| `onboardingSkip` | Pular | Skip |
| `onboardingStepLabel(step, total)` | Passo {step} de {total} | Step {step} of {total} |
| `onboardingWelcomeTitle` | 1% melhor a cada dia | 1% better every day |
| `onboardingWelcomeBody` | Pequenas ações, repetidas todos os dias, viram grandes mudanças. O Habloom ajuda você a cuidar delas. | Small actions, repeated every day, turn into big changes. Habloom helps you look after them. |
| `onboardingWelcomeStart` | Começar | Get started |
| `onboardingStreakTitle` | Sua sequência cresce com você | Your streak grows with you |
| `onboardingStreakBody` | Cada dia cumprido aumenta sua sequência. Um dia ruim não apaga tudo: o escudo segura até 1 falta no começo, e fica mais forte com 21 e 66 dias seguidos. | Every day you complete grows your streak. One bad day doesn't erase it all: the shield covers up to 1 miss at first, and gets stronger at 21 and 66 days in a row. |
| `onboardingStreakContinue` | Continuar | Continue |
| `onboardingFirstHabitTitle` | Seu primeiro hábito | Your first habit |
| `onboardingFirstHabitSkip` | Pular por agora | Skip for now |
| `onboardingNotificationsTitle` | Quer um lembrete? | Want a reminder? |
| `onboardingNotificationsBody` | Avisamos no horário que você escolher, só nos dias do hábito. Você pode mudar isso quando quiser. | We'll remind you at the time you choose, only on the habit's days. You can change this anytime. |
| `onboardingNotificationsAllow` | Permitir notificações | Allow notifications |
| `onboardingNotificationsLater` | Agora não | Not now |

`step` and `total` are `int` placeholders. The save button keeps `habitFormCreate` ("Criar hábito").

## Providers and state

| Provider | Kind | Exposes |
|---|---|---|
| `launchDestinationProvider` | `FutureProvider<LaunchDestination>`, keepAlive | the first route; side effects: `done` for `todayMarkDone`, `inProgress(welcome)` when starting. If `reminderStartup` fails, it counts as "not launched from a notification" |
| `onboardingControllerProvider` | `AsyncNotifier<OnboardingViewState>`, keepAlive | `start`/resume from the stored progress; `next()`, `back()`, `skip()`, `habitSaved()`, `skipHabit()`, `permissionRequestedInForm()`, `allowNotifications()`, `declineNotifications()`. Each writes `onboarding.progress` and then updates `step` / `finished`. `showNotifications` is recomputed when `notificationAccessControllerProvider` or `permissionRequested` changes |
| `reminderStartupProvider` | existing, keepAlive | now `Future<bool>`: `true` when `launchDetails().didNotificationLaunchApp` |
| `notificationAccessControllerProvider` | existing | unchanged; used for the request in step 4 and to read `access` |
| `notificationAccessGatewayProvider` | existing | gains `hasRuntimePermission()` |
| `appSettingsStoreProvider`, `habitRepositoryProvider`, `clockProvider` | existing | unchanged |

## New dependencies

None.

## Test plan

| AC | Test type | Test file |
|---|---|---|
| AC1 | unit + app widget | `test/features/onboarding/domain/launch_decision_test.dart` (table: every progress × rows × notification launch); `test/app/onboarding_launch_test.dart` (fresh DB, `onboarding: null` → Welcome; key now `inProgress(welcome)`) |
| AC2 | unit + app widget | `launch_decision_test.dart`; `onboarding_launch_test.dart` (one case each for an active, an archived and a soft-deleted habit → Today, key `done`); `test/features/habits/data/drift_habit_repository_test.dart` (`hasAnyRow` counts soft-deleted rows) |
| AC3 | app widget | `onboarding_launch_test.dart` (`done`, no habits → Today empty state) |
| AC4 | widget | `test/features/habits/presentation/onboarding_screen_test.dart` ("Começar" → Streak and shield; system back → Welcome; the key follows) |
| AC5 | widget | `onboarding_screen_test.dart` ("Pular" on each of the two steps → Today, key `done`, `FakeNotificationAccessGateway.requestCount == 0`) |
| AC6 | widget | `onboarding_screen_test.dart` (fill and save → one habit with `startDate == clock.today()`; goes to Notifications, or to Today when the step does not apply) |
| AC7 | widget | `onboarding_screen_test.dart` ("Pular por agora" → no habit; next step) |
| AC8 | widget | `onboarding_screen_test.dart` (runtime permission, access `blocked`/`denied` and nothing requested → Notifications; "Permitir notificações" → `requestCount == 1`, Today for a `granted` and for a `denied` answer; "Agora não" → `requestCount == 0`, Today) |
| AC9 | unit + widget | `test/features/onboarding/domain/onboarding_flow_test.dart` (`notificationsStepApplies` table; `steps`, `next`, `previous`, `position`); `onboarding_screen_test.dart` (granted → 3 dots and save → Today; `runtimePermission: false` → 3 dots; reminder turned on in the form → request made, dots 4 → 3, save → Today) |
| AC10 | app widget | `onboarding_launch_test.dart` (finish the flow and skip it; then `handlePopRoute()` returns `false` and the router has a single match, `/today`) |
| AC11 | app widget + application | `onboarding_launch_test.dart` (seeded `inProgress(streakShield)` → Streak and shield; `firstHabit` → empty form; `notifications` with conditions met → Notifications; with access granted → Today and `done`); `test/features/onboarding/application/onboarding_controller_test.dart` (each method writes the key before the state changes; typing in the form writes nothing) |
| AC12 | app widget | `onboarding_launch_test.dart` (`done`, every habit soft-deleted → Today) |
| AC13 | app widget | `onboarding_launch_test.dart` (fresh DB, `FakeNotificationsPlugin.launchDetails` with `didNotificationLaunchApp` → Today, key unchanged; a tap response while on Streak and shield → Today); `test/features/reminders/application/reminder_startup_test.dart` (returns `true`/`false`) |
| AC14 | application | `test/features/backup/application/backup_controller_test.dart` (key set → exported JSON has no `onboarding`; importing a file leaves the key unchanged) |
| AC15 | widget | `test/features/habits/presentation/widgets/onboarding_step_dots_test.dart` (semantics label "Passo 2 de 4" / "Passo 2 de 3"; single node); `onboarding_screen_test.dart` (label on each step) |
| AC16 | widget | `onboarding_screen_test.dart` (en-US smoke: Welcome, Streak and shield and Notifications copy); the existing ARB parity check in `test/app/app_localization_test.dart` |
| AC17 | widget | `onboarding_screen_test.dart` (each step at 360 × 640 dp with `TextScaler.linear(2.0)`: no exception, primary and secondary buttons reachable by scrolling or pinned; `androidTapTargetGuideline`; illustrations have no semantics nodes). Also the form in first-run mode |

Other tests touched: `test/app/router_test.dart` (`/start`, `/onboarding` outside the shell); `habit_form_screen_test.dart` (first-run mode: title, "Pular por agora" in place of X, `onBack` after the discard dialog, `onPermissionRequested` only when a request is made; normal mode unchanged); `platform_notification_access_test.dart` (`hasRuntimePermission` over a mocked channel, `false` on error); `test/core/settings/` unchanged.

## Risks and mitigations

- **Existing app tests pump an empty DB** and would now land on Welcome. `pumpHabloomApp` seeds `done` by default; onboarding tests pass `onboarding: null` or a progress.
- **Back on Notifications.** The spec does not say what it does. The plan closes the app and keeps the progress (resume shows the step again if it still applies). Alternative: treat back as "Agora não". Confirm at review.
- **Kill between saving the habit and writing the next step** (one `await` apart): the next start shows an empty form again with the habit already created, and saving a second one would duplicate it. The window is milliseconds; accepted. Writing the step first would instead risk losing the habit.
- **Launch waits for the notification plugin** (`reminderStartup`) to tell a notification launch apart. Errors count as "not launched from a notification", and the screen is a plain background, so a slow init shows no broken UI. A test pins this with `FakeNotificationsPlugin.launchGate`.
- **Permission state on Android 12 and below with notifications disabled:** `hasRuntimePermission` is `false`, so the step is skipped (the system has no dialog to show), as AC9 requires.
- **Placement in `habits/presentation/`** instead of `onboarding/presentation/` follows rule 8 (it reuses `HabitFormScreen` and `GardenTile`). No rule is broken, so there is no ADR; overview.md records it. An alternative is to move `GardenTile` to `core/widgets` and inject the form through the router, which costs more for no gain now.
- **Large font at 360 × 640:** the intro layout scrolls its content and pins the buttons; AC17 tests cover all four steps.

## Implementation notes

Where the code differs from, or adds to, the plan above (2026-11-05):

- **Back on Notifications** closes the app and keeps the progress, as proposed in Risks; the next start shows the step again if it still applies. `onboarding_screen_test.dart` pins it.
- **Waiting for the plugin.** Riverpod 3 retries a failed provider, and while it retries `reminderStartupProvider.future` never completes, so a plugin failure would keep the launch screen up. `launchDestinationProvider` instead listens to `reminderStartupProvider` and takes its first data, or its first error as "not launched from a notification". `LaunchScreen` and `OnboardingScreen` also open Today if their own provider fails, so the app never stays blank.
- **Dots on the Notifications step** keep 4 until the flow ends, even if the permission changes while the step is open (e.g. after "Permitir notificações" grants it). Before that step, a grant or a request in the form drops them to 3 at once.
- **First habit header.** The form in first-run mode shows the dots and "Pular por agora" in a top row and the title "Seu primeiro hábito" under it, instead of putting the button where the X was next to the title. At 360 dp and 2× text, title and button on one row overflowed. The top rows of the form and the intro pages let the button label wrap rather than overflow.
- **`OnboardingController`** keeps the access controller alive with `ref.listen` and recomputes `showNotifications` on each change, without rebuilding (a rebuild would re-read the store and re-run the resume rules).
- **Test helpers:** `seedOnboardingProgress` / `readOnboardingProgress` live in `test/helpers/provider_helpers.dart`; `test/helpers/screen.dart` sets the 360 × 640 view and the text scale; `FakeNotificationAccessGateway` gained `requestError` to script a failing request.
- **Existing test changed:** the spec 006 "cold start from a body tap" app test used to open Agenda while the plugin was still pending. The launch screen now waits for the plugin, so the test checks that Today is not shown before the plugin answers and is shown after.
