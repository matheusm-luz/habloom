# 006. Reminders: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/006-reminders`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. Two deviations: the `HabitRepository.create` / `update` signature change lives in the data task that implements it (T9), so the tree compiles after every task; and the ARB keys (T12) come before the data layer's `NotificationCopy` (T15), because that class reads them, as well as before presentation (AGENTS.md rule 9). The l10n task near the end (T32) is the en-US check. There are no goldens (no new visual tokens); their place is taken by the accessibility tests and the manual device check (T33), which also covers the parts no host test can prove (reboot, app update, real permission dialog, background action with the app closed).

Default test clock: 2026-11-03 09:00 (Tuesday). Horizon = 3 … 16 Nov. A Mon/Wed/Fri habit has reminders on 4, 6, 9, 11, 13 and 16 Nov.

## Domain (pure Dart, test first)

- [x] T1. `LocalTime` (AC19, value part)
  - Do: write `test/core/time/local_time_test.dart` first: `LocalTime(8, 0)` valid; hour outside 0–23 or minute outside 0–59 throws (assert); `parse('07:30')` → (7, 30); `parse` rejects `'7:30'`, `'24:00'`, `'07:60'`, `'0730'`, `''`; `toIsoString()` zero-pads (`'08:05'`); `parse(toIsoString())` round-trips for 00:00 and 23:59; `minuteOfDay` (07:30 → 450); `compareTo` orders by minute of day; `fromDateTime` drops seconds; `defaultReminder == LocalTime(8, 0)`; `==` / `hashCode`. Implement `lib/core/time/local_time.dart`.
  - Verify: `flutter test test/core/time/local_time_test.dart` passes.

- [x] T2. `Habit.reminderTime` and `HabitDraft` reminder fields (AC1, AC2, AC18, domain part)
  - Do: extend `test/features/habits/domain/habit_test.dart` first: `reminderTime` defaults to `null`, takes part in `==` / `copyWith`. Extend `test/features/habits/domain/habit_draft_test.dart` first: a new draft has `reminderOn == false` and `reminderTime == LocalTime.defaultReminder`, `toReminder() == null`; on → `toReminder() == 08:00`; set 07:30, off, on again → 07:30 kept; off → `toReminder() == null`; `fromHabit` with 07:30 → on + 07:30, with `null` → off + 08:00; a draft that differs from its source only in `reminderOn` or `reminderTime` is dirty, and toggling off and on again back to the saved state is not. Implement in `lib/features/habits/domain/habit.dart` and `habit_draft.dart`; run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test test/features/habits/domain/` passes.

- [x] T3. `PlannedReminder`, `ReminderBody` and reminder ids
  - Do: write `test/features/reminders/domain/planned_reminder_test.dart` first: `==` / `hashCode` over habit id, date, time, title and body; `fingerprint` changes when time, title or body changes and is equal for equal reminders. Write `test/features/reminders/domain/reminder_ids_test.dart` first: the id of (`habitId`, 2026-11-04) is stable across runs (pinned literal), non-negative and < 2^31; different dates give different ids; `assignIds` over a plan with a forced collision (inject a hash function) returns distinct ids by linear probing, and the first reminder keeps its natural id. Implement `lib/features/reminders/domain/planned_reminder.dart` and `reminder_ids.dart` (FNV-1a 32-bit of `habitId|date`, masked to 31 bits).
  - Verify: `flutter test test/features/reminders/domain/` passes.

- [x] T4. `planReminders`: which dates and times (AC3, AC5)
  - Do: write `test/features/reminders/domain/reminder_planner_test.dart` first (table, `FakeClock`): Mon/Wed/Fri at 08:00 → exactly 4, 6, 9, 11, 13, 16 Nov at 08:00 (AC5); daily at 08:00 with now 09:00 → 4 … 16 Nov (today skipped, time passed); daily at 21:00 → 3 … 16 Nov; now exactly 21:00 with reminder 21:00 → today skipped (never early, never "now"); start date 10 Nov → nothing before 10 Nov; habit created today with reminder 21:00 → today included; a check-in on 6 Nov → 6 Nov skipped; reminder off → none; archived → none; habit absent from the input (deleted) → none; horizon parameter respected (`horizonDays: 3` → 3 … 5 Nov); `maxTotal` keeps the nearest first across habits (two daily habits, cap 5 → the 5 earliest date-times); a horizon crossing month and year end (now 2026-12-25) is continuous; title is the habit name. Implement `lib/features/reminders/domain/reminder_planner.dart` (body may be `normal` for now).
  - Verify: `flutter test test/features/reminders/domain/reminder_planner_test.dart` passes.

- [x] T5. `planReminders`: at-risk body (AC4)
  - Do: extend `reminder_planner_test.dart` first (table, reuse `test/helpers/streak_cases.dart` where it fits): for each planned date, `body == atRisk` exactly when `StreakCalculator.compute(today: date)` on the known check-ins says `atRisk`, and `normal` otherwise. Cases: daily, checked through 1 Nov, missed 2 Nov → 3 Nov at risk, later dates at risk until the shield is used up, then streak 0 → normal; never checked → normal; checked yesterday, no miss → normal; Mon/Wed/Fri with a missed Monday → Wednesday at risk; shield exhausted (streak 0) → normal (AC4). Implement the body in `reminder_planner.dart`.
  - Verify: `flutter test test/features/reminders/domain/reminder_planner_test.dart` passes.

- [x] T6. `reconcileReminders` (AC6, AC9, AC10, domain part)
  - Do: write `test/features/reminders/domain/reminder_reconciliation_test.dart` first (table): desired equals pending (same payload fingerprint) → nothing to do; desired not pending → scheduled; pending not desired → cancelled; pending with a different fingerprint (time, name or body changed) → cancelled and rescheduled (AC10); pending with a malformed payload (`null` ref payload) → cancelled; shown for a date now checked → cancelled (AC6); shown for an archived habit, an absent (deleted) habit or a habit with no reminder → cancelled (AC9); shown for a live, unchecked date → kept; undo before the time (date back in desired, nothing pending) → scheduled again (AC6); ids for scheduled reminders do not clash with ids that stay pending. Implement `lib/features/reminders/domain/reminder_reconciliation.dart` (`ScheduledReminderRef`, `ReminderPlanDiff`, `reconcileReminders`).
  - Verify: `flutter test test/features/reminders/domain/reminder_reconciliation_test.dart` passes.

- [x] T7. `ReminderScheduler`, `NotificationAccess` and test fakes
  - Do: add `lib/features/reminders/domain/reminder_scheduler.dart` (`pending()`, `shown()`, `schedule(PlannedReminder, id)`, `cancel(id)`) and `notification_access.dart` (`NotificationAccess { granted, denied, blocked }`, `NotificationAccessGateway` with `current()`, `request()`, `openSettings()`). Add `test/helpers/fake_reminders.dart`: `FakeReminderScheduler` (in-memory pending / shown, `deliver(id)` moves pending to shown, call log) and `FakeNotificationAccessGateway` (settable state, scripted `request()` result, `openSettings` count). Write `test/helpers/fake_reminders_test.dart` for the fakes' own behaviour.
  - Verify: `flutter test test/helpers/fake_reminders_test.dart test/features/reminders/domain/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod|timezone|flutter_local_notifications)|/data/|/application/|/presentation/" lib/features/reminders/domain lib/core/time/local_time.dart` finds nothing.

## Data

- [x] T8. `reminder_time` column, schema v4 and migration (AC19)
  - Do: extend `test/core/db/converters_test.dart` first: `LocalTimeConverter` maps `'07:30'` ↔ `LocalTime(7, 30)` and `null` ↔ `null`. Add `LocalTimeConverter` to `lib/core/db/converters.dart`; add `reminderTime` (`text().nullable().map(const LocalTimeConverter())()`) to `habits_table.dart`; bump `schemaVersion` to 4 with `from3To4` adding the column; run `dart run build_runner build -d` and `dart run drift_dev make-migrations` (new `drift_schemas/default/drift_schema_v4.json`, regenerated `app_database.steps.dart`, `test/core/db/generated/schema_v4.dart`). Extend `test/core/db/migration_test.dart`: v1, v2, v3 → v4 `migrateAndValidate`; a habit inserted at v3 reads `reminder_time IS NULL` at v4; the existing "opened by the vX app" tests target v4.
  - Verify: `flutter test test/core/db/` passes; `git status` shows the v4 schema JSON and generated files.

- [x] T9. Map and write `reminderTime` (AC19, AC2 data part)
  - Do: extend `test/features/habits/data/habit_mapper_test.dart` and `drift_habit_repository_test.dart` first: a row with `'07:30'` maps to `Habit.reminderTime == LocalTime(7, 30)` and `NULL` to `null`; `create(..., reminderTime: 07:30)` persists it; `update(..., reminderTime: null)` clears it and bumps `updatedAt`; the `habitsProvider` stream emits the new value. Change `HabitRepository.create` / `update` in `lib/features/habits/domain/habit_repository.dart` to take `LocalTime? reminderTime`; implement in `habit_mapper.dart` and `drift_habit_repository.dart`; update callers (`HabitEditorController` passes `null` for now) and test fakes.
  - Verify: `flutter test test/features/habits/` passes.

- [x] T10. Idempotent `CheckInRepository.markDone` (AC7, AC8, data part)
  - Do: extend `test/features/checkins/data/drift_check_in_repository_test.dart` (and `check_ins_dao_test.dart` if the DAO gains a method) first: no row → inserts one, returns `true`; live row → no write, no `updatedAt` change, returns `false`; soft-deleted row (after an undo) → restores the latest one (`deletedAt == null`, `updatedAt` bumped), returns `true`, no second row; calling it twice leaves exactly one live row; runs in one transaction. Add `markDone(habitId, date)` to `lib/features/checkins/domain/check_in_repository.dart` and implement it in `drift_check_in_repository.dart` / `check_ins_dao.dart`, reusing `toggle`'s restore path.
  - Verify: `flutter test test/features/checkins/` passes.

- [x] T11. Share the drift connection across isolates (AC7, infrastructure part)
  - Do: set `DriftNativeOptions(shareAcrossIsolates: true)` in `lib/core/db/connection.dart`. Check that `test/helpers/test_database.dart` still uses an in-memory executor (unaffected). Add a comment pointing to plan › Approach.
  - Verify: `flutter test` passes (whole suite); `flutter analyze` 0 issues.

## Strings (before `NotificationCopy` and presentation)

- [x] T12. ARB keys (AC20, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: `habitFormReminderTime('08:00')` → "Horário do lembrete, 08:00" / "Reminder time, 08:00"; `habitDetailSubtitleReminder('Seg, Qua, Sex', '07:30')` → "Seg, Qua, Sex · lembrete às 07:30" / "… · reminder at 07:30"; both notification bodies, the action and the channel strings in pt and en. Add every key from the plan's l10n table to `lib/l10n/app_pt.arb` (with `@key` descriptions and typed `String` placeholders) and `app_en.arb`. Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Data (platform)

- [x] T13. Dependencies and Android setup (AC11, config part)
  - Do: `flutter pub add flutter_local_notifications timezone flutter_timezone` (caret ranges, latest stable). In `android/app/build.gradle.kts` enable `isCoreLibraryDesugaringEnabled` and add `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:<latest>")`. In `AndroidManifest.xml` add `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` and the plugin's `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver` (intent filters `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON`, `com.htc.intent.action.QUICKBOOT_POWERON`) and `ActionBroadcastReceiver`. Add `android/app/src/main/res/drawable/ic_stat_habloom.xml` (monochrome stroke vector of the logo, white on transparent). Write `test/android/manifest_test.dart` first: parses the manifest and asserts both permissions, the boot receiver with its intent filters, and the action receiver.
  - Verify: `flutter test test/android/manifest_test.dart` passes; `flutter build apk --debug` exits 0.

- [x] T14. `ReminderPayload` (AC7, AC13, payload part)
  - Do: write `test/features/reminders/data/reminder_payload_test.dart` first: encode → `{"habitId":…,"date":"2026-11-04","fingerprint":…,"zone":…}`; decode round-trips; `null`, empty, non-JSON, missing key, bad date → `null`; with a current zone, a payload from another zone (or without one) → `null`. Implement `lib/features/reminders/data/reminder_payload.dart` (and the mapping to `ScheduledReminderRef`).
  - Verify: `flutter test test/features/reminders/data/reminder_payload_test.dart` passes.

- [x] T15. `NotificationCopy` (AC13, AC20, copy part)
  - Do: write `test/features/reminders/data/notification_copy_test.dart` first: for locale `pt_BR` (and an unsupported one such as `fr_FR`, which resolves like the app does) → title is the habit name, `normal` → "Hora de cuidar do seu hábito.", `atRisk` → "Sua sequência está em risco. Um check-in hoje salva ela.", action "Marcar como feito", channel "Lembretes de hábitos" / "Avisos no horário que você escolheu para cada hábito."; for `en_US` → the en copy. Implement `lib/features/reminders/data/notification_copy.dart` (`lookupAppLocalizations(resolveAppLocale(locale))`, locale injected; default from `PlatformDispatcher.instance.locale`).
  - Verify: `flutter test test/features/reminders/data/notification_copy_test.dart` passes.

- [x] T16. `LocalNotificationsScheduler` (AC7, AC12, AC13, scheduler part)
  - Do: write `test/features/reminders/data/local_notifications_scheduler_test.dart` first, with the plugin injected and faked: `schedule` calls `zonedSchedule` with `AndroidScheduleMode.inexactAllowWhileIdle`, the given id, title, body, the encoded payload, channel id/name/description from `NotificationCopy`, small icon `ic_stat_habloom`, one action `mark_done` labelled "Marcar como feito" with `showsUserInterface: false` and `cancelNotification: true`; the `TZDateTime` is 08:00 wall-clock on the date in `tz.local`, and still 08:00 after `tz.setLocalLocation` switches from `America/Sao_Paulo` to `Europe/Lisbon` (AC12); a 02:30 reminder on 2027-03-14 in `America/New_York` (DST gap) is never earlier than 02:30 local; `pending()` / `shown()` map plugin requests and active notifications to `ScheduledReminderRef` (malformed payload → ref with `null` payload; a pending one scheduled in another zone → `null` payload, a shown one keeps its payload); `cancel(id)` cancels; `initialize` creates the channel and registers the foreground and background handlers. Implement `lib/features/reminders/data/local_notifications_scheduler.dart` (including `refreshLocalTimeZone()` via `flutter_timezone`).
  - Verify: `flutter test test/features/reminders/data/` passes.

- [x] T17. `PlatformNotificationAccess` and the `MainActivity` channel (AC14, AC15, gateway part)
  - Do: write `test/features/reminders/data/platform_notification_access_test.dart` first, with the plugin faked and `app.habloom/notifications` mocked through `TestDefaultBinaryMessengerBinding`: enabled → `granted`; not enabled + `canAskAgain` true → `denied`; not enabled + `canAskAgain` false → `blocked`; Android ≤ 12 (no runtime permission) and not enabled → `blocked`; `request()` returns the state after `requestNotificationsPermission()`; `openSettings()` calls the plugin's `openAppNotificationSettings()`; a `MissingPluginException` maps to `blocked`, never throws. Implement `lib/features/reminders/data/platform_notification_access.dart` and the channel in `android/app/src/main/kotlin/app/habloom/habloom/MainActivity.kt` (`canAskAgain` → `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)`).
  - Verify: `flutter test test/features/reminders/data/platform_notification_access_test.dart` passes; `flutter build apk --debug` exits 0.

## Application

- [x] T18. Reminder providers and default test overrides
  - Do: implement `lib/features/reminders/application/reminder_providers.dart` (`reminderSchedulerProvider`, `notificationAccessGatewayProvider`, keepAlive). Add `FakeReminderScheduler` / `FakeNotificationAccessGateway` (granted) to the default overrides in `test/helpers/pump_app.dart` and `provider_helpers.dart`, so no existing test touches the plugin. Run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test` passes (whole suite, no `MissingPluginException`).

- [x] T19. `HabitEditorController` reminder (AC1, AC2, AC18, controller part)
  - Do: extend `test/features/habits/application/habit_editor_controller_test.dart` first: new → `reminderOn` false; `setReminderOn(true)` → 08:00; `setReminderTime(07:30)` then save → the habit has 07:30; reopen the edit controller → on + 07:30; `setReminderOn(false)` then save → `reminderTime == null`; changing only the reminder makes `isDirty` true. Implement `setReminderOn`, `setReminderTime` and pass `draft.toReminder()` on save in `habit_editor_controller.dart`.
  - Verify: `flutter test test/features/habits/application/habit_editor_controller_test.dart` passes.

- [x] T20. `ReminderSync.resync` (AC2, AC5, AC10)
  - Do: write `test/features/reminders/application/reminder_sync_test.dart` first (in-memory DB, `FakeClock`, `FakeReminderScheduler`): `resync()` with a Mon/Wed/Fri 08:00 habit → the fake holds exactly 4, 6, 9, 11, 13, 16 Nov at 08:00 (AC5); a second `resync()` with no change makes no `schedule` / `cancel` calls; save with the reminder off through `HabitEditorController` → no pending for that habit (AC2); edit time to 07:00 and schedule to Tue/Thu → pending follows (AC10); two `resync()` calls started together run one after the other and the last uses the latest inputs (serialised, dirty flag). Implement `lib/features/reminders/application/reminder_sync.dart` (plan → `pending()` / `shown()` → `reconcileReminders` → cancel / schedule).
  - Verify: `flutter test test/features/reminders/application/reminder_sync_test.dart` passes.

- [x] T21. `ReminderSync` triggers (AC6, AC9, AC12, application part)
  - Do: extend `reminder_sync_test.dart` first, without calling `resync()` directly: with the provider kept alive, `CheckInActions.toggle(habit, today)` before a 21:00 reminder → today's pending one is gone; a shown one (`deliver`) is removed; toggle again → today's pending again (AC6); `HabitActions.archive` / `delete` → no pending or shown for that habit; `restore` → pending again (AC9); `FakeClock` crossing midnight → the horizon moves one day; `AppLifecycleState.resumed` → `refreshLocalTimeZone()` called and a resync runs (AC12). Implement the listeners (`habitsProvider`, `checkInsProvider`, `todayProvider`, lifecycle) in `reminder_sync.dart`; the time zone refresh goes through an injectable function so tests can count it.
  - Verify: `flutter test test/features/reminders/application/` passes.

- [x] T22. `ReminderActions.markDone` and responses (AC7, AC8)
  - Do: write `test/features/reminders/application/reminder_actions_test.dart` first (table): payload for today → check-in on today, then a resync (shown removed); payload for today − 7 → recorded; payload for today − 8 → no write; archived habit → no write; deleted / unknown habit → no write; already checked → no write, `updatedAt` unchanged; malformed payload → no write, no throw (AC8). `handleResponse` with action id `mark_done` calls `markDone`; with no action id emits on `openTodayRequests` (AC13). Implement `lib/features/reminders/application/reminder_actions.dart` using `CheckInWindow.canEdit` and `CheckInRepository.markDone`.
  - Verify: `flutter test test/features/reminders/application/reminder_actions_test.dart` passes.

- [x] T23. Background handler and app wiring (AC7, AC13, app part)
  - Do: extend `test/app/app_test.dart` first: pumping `HabloomApp` keeps `reminderSyncProvider` alive and runs one resync at start; a body-tap response (no action id) on any tab → Today; a cold-start launch detail with a body tap → Today. Implement `lib/features/reminders/application/reminder_background.dart` (`@pragma('vm:entry-point') notificationTapBackground`: `WidgetsFlutterBinding.ensureInitialized`, `DartPluginRegistrant.ensureInitialized`, `tz.initializeTimeZones`, container, `markDone`, dispose); `tz.initializeTimeZones()` and scheduler `initialize` in `lib/main.dart`; watch `reminderSyncProvider` and listen to `openTodayRequests` → `router.go(AppRoutes.today)` in `lib/app/app.dart`. Write `test/features/reminders/application/reminder_background_test.dart`: the handler with an overridden container records the check-in for a valid payload and disposes the container.
  - Verify: `flutter test test/app/ test/features/reminders/` passes.

- [x] T24. `NotificationAccessController` (AC14, AC15, application part)
  - Do: write `test/features/reminders/application/notification_access_controller_test.dart` first: initial state from `current()`; `request()` updates to the gateway's result; `openSettings()` delegates; after the gateway flips to `granted`, `AppLifecycleState.resumed` refreshes the state. Implement `lib/features/reminders/application/notification_access_controller.dart` (autoDispose `AsyncNotifier`). Run build_runner.
  - Verify: `flutter test test/features/reminders/application/notification_access_controller_test.dart` passes.

## Presentation

- [x] T25. `formatReminderTime` and `habitSubtitle` (AC16, helper part)
  - Do: extend `test/features/habits/presentation/habit_icon_visuals_test.dart` first: `formatReminderTime` 07:30 → "07:30" with `alwaysUse24HourFormat: true`, "7:30 AM" in en with 12 h; `habitSubtitle` Mon/Wed/Fri + 07:30 → "Seg, Qua, Sex · lembrete às 07:30"; without reminder → "Seg, Qua, Sex"; archived → the schedule only, with no reminder part (the separate "Arquivado" line stays as today). Implement both in `habit_icon_visuals.dart`.
  - Verify: `flutter test test/features/habits/presentation/habit_icon_visuals_test.dart` passes.

- [x] T26. `ReminderField` widget (AC1, AC14, AC21, widget part)
  - Do: write `test/features/habits/presentation/widgets/reminder_field_test.dart` first, feeding values: label "Lembrete"; off → switch off, "Sem lembrete", no time field; on 08:00 → time field "08:00", helper "Nos dias programados do hábito."; tapping the time field opens `showTimePicker` and confirming 07:30 calls `onTimeChanged(07:30)`; access `denied` → hint "As notificações estão desativadas. Sem elas, o lembrete não aparece." with bell-off icon, `alertBackground` / `alertText`, action "Permitir" calls `onRequest`; `blocked` → "Abrir configurações" calls `onOpenSettings`; `granted` or switch off → no hint; semantics "Ativar lembrete" (toggle), "Horário do lembrete, 08:00" (button); targets ≥ 48 dp. Implement `lib/features/habits/presentation/widgets/reminder_field.dart` (theme tokens only, `LucideIcons.bellOff`).
  - Verify: `flutter test test/features/habits/presentation/widgets/reminder_field_test.dart` passes.

- [x] T27. Reminder in New / Edit habit (AC1, AC2, AC18)
  - Do: extend `test/features/habits/presentation/habit_form_screen_test.dart` first: New habit → "Lembrete" below "Frequência" and above the shield card, switch off, no time (AC1); switch on → "08:00"; set 07:30 and save → reopen Edit → switch on with "07:30"; turn off and save → the habit has no reminder and the fake scheduler has nothing pending for it (AC2); in Edit change only the reminder and go back → "Descartar alterações?" (AC18). Wire `ReminderField` into `habit_form_screen.dart` between `FrequencyPicker` and `_StreakInfoCard`.
  - Verify: `flutter test test/features/habits/presentation/habit_form_screen_test.dart` passes.

- [x] T28. Permission flow in the form (AC14, AC15)
  - Do: extend `habit_form_screen_test.dart` first with `FakeNotificationAccessGateway`: `granted` → switch on, no `request()`, no hint; `denied` → switch on calls `request()` once; result `denied` → hint with "Permitir", switch stays on, Save enabled and the reminder persists (AC14); tap "Permitir" → `request()` again; result `blocked` → "Abrir configurações", tap → `openSettings()` (AC14); gateway flips to `granted` + `AppLifecycleState.resumed` → hint gone (AC15); an Edit form opening with the reminder on and access `blocked` shows the hint without requesting. Implement in `habit_form_screen.dart` using `notificationAccessControllerProvider`.
  - Verify: `flutter test test/features/habits/presentation/habit_form_screen_test.dart` passes.

- [x] T29. Habit detail subtitle (AC16)
  - Do: extend `test/features/habits/presentation/habit_detail_screen_test.dart` first: Mon/Wed/Fri + 07:30 → "Seg, Qua, Sex · lembrete às 07:30"; no reminder → "Seg, Qua, Sex"; archived with a reminder → "Arquivado"; editing the reminder from the detail updates the subtitle on return. Use `habitSubtitle` in `habit_detail_screen.dart`.
  - Verify: `flutter test test/features/habits/presentation/habit_detail_screen_test.dart` passes.

- [x] T30. Metrics insight closing line (AC17)
  - Do: extend `test/features/habits/presentation/widgets/metrics_insight_card_test.dart` first: `hasReminder: false` → "Que tal um lembrete nesse dia?"; `true` → "Que tal planejar esse dia com mais carinho?". Extend `metrics_screen_test.dart`: the seeded "Treinar 30 minutos" insight shows the reminder line, and after giving the habit a reminder (through Edit) the original line. Implement in `metrics_insight_card.dart` / `metrics_screen.dart` (`insight.habit.reminderTime != null`).
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_insight_card_test.dart test/features/habits/presentation/metrics_screen_test.dart` passes.

- [x] T31. Accessibility (AC21)
  - Do: extend `test/features/habits/presentation/accessibility_test.dart` first at 412 dp and 360 dp: New habit with the reminder on and a `denied` hint → labels "Ativar lembrete", "Horário do lembrete, 08:00", "Permitir"; `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`, `textContrastGuideline`; no overflow. Extend `habit_detail_accessibility_test.dart`: the subtitle with the reminder part is read as one text. Fix widgets if any check fails.
  - Verify: `flutter test test/features/habits/presentation/accessibility_test.dart test/features/habits/presentation/habit_detail_accessibility_test.dart` passes.

## l10n

- [x] T32. en-US copy (AC20)
  - Do: add en-US smoke tests (device locale `en_US`) to `habit_form_screen_test.dart` and `habit_detail_screen_test.dart`: "Reminder", "No reminder", "On the habit's scheduled days.", "Notifications are off. Without them, the reminder won't show.", "Allow" / "Open settings", subtitle "Mon, Wed, Fri · reminder at 7:30 AM" (12 h device) and the insight "How about a reminder on that day?". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/ test/features/reminders/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/core/widgets` finds no string literals; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart' --glob '!**/domain/**'` finds nothing (the domain's FNV-1a hash constants are not colors); `rg "DateTime\.now\(\)" lib --glob '!lib/core/time/**'` finds nothing.

## Manual check (in place of goldens / integration)

- [ ] T33. Device check (AC7, AC11, AC12, AC13, AC14)
  - Do: on an Android 13+ emulator or device (`flutter run --release`), and once on Android 12 or below: set a reminder 2 min ahead → notification with the habit name, the right body, the stroke small icon, channel "Lembretes de hábitos" in system settings; tap the body → app opens on Today (AC13); with the app **closed**, tap "Marcar como feito" → app does not open, notification gone, Today shows it done on open; repeat with the app open on Today → updates at once (AC7); `adb reboot` and `adb install -r` with a pending reminder → it still fires without opening the app (AC11); change the time zone, reopen the app → fires at the same wall-clock time (AC12); first switch on → system dialog; deny → "Permitir"; deny twice → "Abrir configurações" opens the app's notification settings; allow there and return → hint gone (AC14, AC15); TalkBack reads the switch, time field and hint action; no emoji.
  - Verify: findings noted in the PR description, and any fixes made with tests.

## Docs and final

- [x] T34. Docs
  - Do: `docs/architecture/data-model.md`: `habits.reminder_time`, schema v4, `CheckInRepository.markDone`, a "Derived" row for planned reminders (`features/reminders/domain/reminder_planner.dart`), export note, remove `reminder_time` from the "Not added yet" line. `docs/architecture/overview.md`: `reminders/` layers, `ReminderSync`, the background isolate and the shared drift isolate. `docs/architecture/tech-stack.md`: installed versions of the three packages and core library desugaring. `docs/specs/README.md`: spec 006 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [ ] T35. Final: run `/verify 006`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and `flutter build apk --release`, and paste the output. Walk through AC1–AC21 against the tests above and the T33 device check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 006` report with real command outputs; every AC ticked.
