# 006. Reminders: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

A habit gets an optional `reminderTime` (a new `LocalTime` value object in `core/time/`, stored as `habits.reminder_time` `'HH:mm'`, schema v4). The form, Habit detail and the Metrics insight read it like any other habit field.

Notifications are **one-shot, per (habit, date)**, never a repeating alarm: each date needs its own decision (skip checked dates, at-risk body), which a repeating `matchDateTimeComponents` notification cannot express. The rules live in pure Dart in `features/reminders/domain/`:

1. `planReminders` turns habits + completed dates + "now" into the desired `PlannedReminder`s for a **horizon of 14 days** (today … today + 13), capped at **300** in total, nearest first. Each has a habit id, date, time, title (habit name) and a `ReminderBody` (`normal` / `atRisk`, from `StreakCalculator.compute(today: date)` on the known check-ins, so "no new check-ins" is assumed).
2. `reconcileReminders` diffs that desired set against what the OS has (pending requests and shown notifications, identified by a JSON payload `{habitId, date, fingerprint, zone}`) and returns the ids to cancel and the reminders to schedule. The OS stores a pending notification as an absolute instant in the zone it was scheduled in, so a pending one whose `zone` differs from the current `tz.local` is reported with a `null` payload and is cancelled and rescheduled at the new wall-clock time (AC12). A shown notification is removed when its date is now checked or its habit is archived, deleted or has no reminder; otherwise it stays in the tray.

The OS side is a `ReminderScheduler` interface (domain) implemented with `flutter_local_notifications` (data): `zonedSchedule` with `AndroidScheduleMode.inexactAllowWhileIdle` at `TZDateTime(tz.local, date, time)`, one "Marcar como feito" action, the monochrome small icon and the "Lembretes de hábitos" channel. The plugin's boot / package-replaced receivers re-register pending alarms after a restart or app update (AC11) without opening the app.

Keeping things in sync does not touch each action. A keep-alive `ReminderSync` (application) listens to `habitsProvider`, `checkInsProvider` and `todayProvider` and reconciles after every change, serialised (a run in progress marks the state dirty and runs once more with the latest inputs). That covers save, archive, restore, delete and check-ins from Today, Habit detail and Agenda in one place. It also reconciles at app start and on every resume, after refreshing `tz.local` from `flutter_timezone`, which handles time zone and clock changes (AC12) and heals a lost schedule. `HabloomApp` watches it, as it already does with `appDatabaseProvider`.

"Marcar como feito" runs in the plugin's **background isolate** (`@pragma('vm:entry-point')` top-level handler). It builds a `ProviderContainer`, opens the same database and calls `ReminderActions.markDone(payload)`. That reads the habit (missing = deleted), checks `CheckInWindow.canEdit` for the notification's date, calls a new **idempotent** `CheckInRepository.markDone` (never `toggle`, which would un-check an already checked date) and reconciles. The plugin dismisses the notification itself (`cancelNotification: true`). So that an open app sees the write at once (AC7), the connection is opened with `DriftNativeOptions(shareAcrossIsolates: true)`. Both isolates then talk to one drift server isolate, and the main isolate's `watch` streams emit. The same handler serves the foreground callback, in case the plugin delivers the action there.

Tapping the notification body has no action id; the foreground callback (or `getNotificationAppLaunchDetails` on a cold start) sends the router to `AppRoutes.today`.

Permission state is a `NotificationAccess` enum (`granted`, `denied` = can ask again, `blocked` = permanently denied or turned off for the app). The source is a `NotificationAccessGateway` (domain interface). Its data implementation uses the plugin's `areNotificationsEnabled()` / `requestNotificationsPermission()` `openAppNotificationSettings()` (which opens `Settings.ACTION_APP_NOTIFICATION_SETTINGS`), and a small `MethodChannel` in `MainActivity.kt` for the one thing the plugin lacks: `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)` (to tell `denied` from `blocked`). The form re-reads the state on resume (AC15). On Android 12 and below, "not enabled" maps to `blocked`.

Notification copy is localised without a `BuildContext`: `lookupAppLocalizations(resolveAppLocale(PlatformDispatcher.instance.locale))`, the same resolution the app uses (AC20). The channel is re-created on each start so its name follows a language change.

## Data model changes

- `habits.reminder_time TEXT NULL`: local wall-clock time `'HH:mm'` (24 h, zero-padded); `NULL` = no reminder. Drift `text().nullable().map(const LocalTimeConverter())()`.
- `schemaVersion` 3 → **4**. Migration step `from3To4: (m, schema) => m.addColumn(schema.habits, schema.habits.reminderTime)`. Existing habits read `NULL` (no reminder, AC19).
- `dart run drift_dev make-migrations`: new `drift_schemas/default/drift_schema_v4.json`, regenerated `app_database.steps.dart` and `test/core/db/generated/` (`schema_v4.dart`).
- Migration tests: v1/v2/v3 → v4 `migrateAndValidate`; a v3 habit survives with `reminderTime == null`; the existing "opened by the vX app" tests target v4.
- No change to `check_ins`. `CheckInRepository` gains `markDone(habitId, date)`. Inside one transaction it does nothing when a live row exists; otherwise it restores the latest soft-deleted row or inserts one, as `toggle` does. It returns whether it changed anything.
- Export format: habits gain an optional `reminderTime` (`"HH:mm"` or null) when backup ships; noted in data-model.md.
- Docs: `docs/architecture/data-model.md` (column, schema v4, `markDone`, derived "planned reminders" row, the `reminder_time` "not added yet" line removed). `docs/architecture/overview.md` (`reminders/` layers, `ReminderSync`, background isolate, shared drift isolate). `docs/architecture/tech-stack.md` (versions installed, desugaring).

## Files

| Layer | File | Change |
|---|---|---|
| core | `lib/core/time/local_time.dart` | new: `LocalTime(hour, minute)`, validation, `parse`/`toIsoString` (`HH:mm`), `compareTo`, `minuteOfDay`, `fromDateTime`, `defaultReminder` (08:00) |
| core | `lib/core/db/converters.dart` | modify: `LocalTimeConverter` |
| core | `lib/core/db/app_database.dart` | modify: `schemaVersion` 4, `from3To4` |
| core | `lib/core/db/connection.dart` | modify: `DriftNativeOptions(shareAcrossIsolates: true)` |
| core | `drift_schemas/…v4.json`, `app_database.steps.dart`, `test/core/db/generated/…` | generated |
| domain | `lib/features/habits/domain/habit.dart` | modify: `LocalTime? reminderTime` |
| domain | `lib/features/habits/domain/habit_draft.dart` | modify: `reminderOn` (bool), `reminderTime` (`LocalTime`, default 08:00, kept while off), `toReminder()`; `fromHabit` fills both |
| domain | `lib/features/habits/domain/habit_repository.dart` | modify: `create` / `update` take `LocalTime? reminderTime` |
| domain | `lib/features/checkins/domain/check_in_repository.dart` | modify: `markDone` |
| domain | `lib/features/reminders/domain/planned_reminder.dart` | new: `PlannedReminder`, `ReminderBody`, `fingerprint` |
| domain | `lib/features/reminders/domain/reminder_planner.dart` | new: `planReminders(habits, completedDates, now, {horizonDays = 14, maxTotal = 300})` |
| domain | `lib/features/reminders/domain/reminder_ids.dart` | new: stable 31-bit id per (habit, date) (FNV-1a of `habitId\|date`), linear probing on collision inside one plan |
| domain | `lib/features/reminders/domain/reminder_reconciliation.dart` | new: `reconcileReminders(desired, pending, shown, liveHabits, completedDates)` → `(toCancel, toSchedule)`; `ScheduledReminderRef` (id + parsed payload) |
| domain | `lib/features/reminders/domain/reminder_scheduler.dart` | new: interface `pending()`, `shown()`, `schedule(PlannedReminder, id)`, `cancel(id)` |
| domain | `lib/features/reminders/domain/notification_access.dart` | new: `NotificationAccess` enum + `NotificationAccessGateway` interface (`current()`, `request()`, `openSettings()`) |
| data | `lib/features/habits/data/habits_table.dart` | modify: `reminderTime` column |
| data | `lib/features/habits/data/habit_mapper.dart`, `drift_habit_repository.dart` | modify: map / write `reminderTime` |
| data | `lib/features/checkins/data/drift_check_in_repository.dart`, `check_ins_dao.dart` | modify: `markDone` |
| data | `lib/features/reminders/data/reminder_payload.dart` | new: JSON encode / decode of `{habitId, date, fingerprint, zone}`; malformed payload, or a pending one scheduled in another zone → `null` (cancelled) |
| data | `lib/features/reminders/data/notification_copy.dart` | new: localised title/body/action/channel strings from the device locale |
| data | `lib/features/reminders/data/local_notifications_scheduler.dart` | new: `ReminderScheduler` on `FlutterLocalNotificationsPlugin` (init, channel, `zonedSchedule` inexact, action `mark_done`, icon `ic_stat_habloom`, `tz.local` refresh via `flutter_timezone`) |
| data | `lib/features/reminders/data/platform_notification_access.dart` | new: `NotificationAccessGateway` on the plugin (`areNotificationsEnabled`, `requestNotificationsPermission`, `openAppNotificationSettings`) + `MethodChannel('app.habloom/notifications')` (`canAskAgain`) |
| application | `lib/features/habits/application/habit_editor_controller.dart` | modify: `setReminderOn(bool)`, `setReminderTime(LocalTime)`, save passes `draft.toReminder()` |
| application | `lib/features/reminders/application/reminder_providers.dart` | new: `reminderSchedulerProvider`, `notificationAccessGatewayProvider` (keepAlive, overridable) |
| application | `lib/features/reminders/application/reminder_sync.dart` | new: `ReminderSync` keep-alive notifier (listens to habits, check-ins, today, resume; serialised `resync()`) |
| application | `lib/features/reminders/application/reminder_actions.dart` | new: `ReminderActions.markDone(payload)`, `onNotificationResponse` (action → markDone, body tap → `openToday` stream) |
| application | `lib/features/reminders/application/notification_access_controller.dart` | new: `AsyncNotifier<NotificationAccess>`; `request()`, `openSettings()`, refresh on resume |
| application | `lib/features/reminders/application/reminder_background.dart` | new: `@pragma('vm:entry-point') notificationTapBackground` top-level handler (binding + `DartPluginRegistrant`, container, `markDone`, dispose) |
| app | `lib/app/app.dart` | modify: watch `reminderSyncProvider`; listen to notification taps → `router.go(AppRoutes.today)` |
| app | `lib/main.dart` | modify: `tz.initializeTimeZones()` before `runApp` |
| presentation | `lib/features/habits/presentation/widgets/reminder_field.dart` | new: "Lembrete" row (switch, helper, time field opening `showTimePicker`, permission hint with "Permitir" / "Abrir configurações", bell-off icon, alert colors) |
| presentation | `lib/features/habits/presentation/habit_form_screen.dart` | modify: `ReminderField` between `FrequencyPicker` and `_StreakInfoCard`; turning the switch on requests permission when not granted |
| presentation | `lib/features/habits/presentation/habit_icon_visuals.dart` | modify: `formatReminderTime(context, LocalTime)` (device time format via `MaterialLocalizations` + `alwaysUse24HourFormat`), `habitSubtitle(habit, l10n, context)` |
| presentation | `lib/features/habits/presentation/habit_detail_screen.dart` | modify: subtitle with reminder part when on and not archived |
| presentation | `lib/features/habits/presentation/widgets/metrics_insight_card.dart`, `metrics_screen.dart` | modify: `hasReminder` picks the closing line |
| android | `android/app/src/main/AndroidManifest.xml` | modify: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`; plugin receivers `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver` (`BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON`), `ActionBroadcastReceiver` |
| android | `android/app/build.gradle.kts` | modify: core library desugaring (required by the plugin) |
| android | `android/app/src/main/kotlin/.../MainActivity.kt` | modify: `app.habloom/notifications` channel (`canAskAgain`) |
| android | `android/app/src/main/res/drawable/ic_stat_habloom.xml` | new: monochrome stroke vector of the logo |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys below |

### l10n keys

| Key | pt-BR | en-US |
|---|---|---|
| `habitFormReminderLabel` | Lembrete | Reminder |
| `habitFormReminderSwitch` | Ativar lembrete | Turn on reminder |
| `habitFormReminderOff` | Sem lembrete | No reminder |
| `habitFormReminderHelper` | Nos dias programados do hábito. | On the habit's scheduled days. |
| `habitFormReminderTime(time)` | Horário do lembrete, {time} | Reminder time, {time} |
| `habitFormReminderPermissionHint` | As notificações estão desativadas. Sem elas, o lembrete não aparece. | Notifications are off. Without them, the reminder won't show. |
| `habitFormReminderPermissionAllow` | Permitir | Allow |
| `habitFormReminderPermissionSettings` | Abrir configurações | Open settings |
| `habitDetailSubtitleReminder(schedule, time)` | {schedule} · lembrete às {time} | {schedule} · reminder at {time} |
| `reminderNotificationBody` | Hora de cuidar do seu hábito. | Time to tend to your habit. |
| `reminderNotificationBodyAtRisk` | Sua sequência está em risco. Um check-in hoje salva ela. | Your streak is at risk. A check-in today saves it. |
| `reminderNotificationMarkDone` | Marcar como feito | Mark as done |
| `reminderChannelName` | Lembretes de hábitos | Habit reminders |
| `reminderChannelDescription` | Avisos no horário que você escolheu para cada hábito. | Alerts at the time you chose for each habit. |
| `metricsInsightSuggestionReminder` | Que tal um lembrete nesse dia? | How about a reminder on that day? |

## Providers and state

| Provider | Kind | Exposes |
|---|---|---|
| `reminderSchedulerProvider` | `Provider<ReminderScheduler>`, keepAlive | the plugin scheduler; tests override with `FakeReminderScheduler` |
| `notificationAccessGatewayProvider` | `Provider<NotificationAccessGateway>`, keepAlive | platform gateway; tests override with a fake |
| `reminderSyncProvider` | `Notifier<void>`, keepAlive | listens to `habitsProvider`, `checkInsProvider`, `todayProvider` and app resume; `resync()` (plan → read OS state → reconcile → apply) |
| `reminderActionsProvider` | `Notifier<void>`, keepAlive | `markDone(ReminderPayload)`, `handleResponse(...)`, `openTodayRequests` stream |
| `notificationAccessControllerProvider` | `AsyncNotifier<NotificationAccess>` (autoDispose, the form watches it) | current state; `request()`, `openSettings()`; refreshes on resume |
| `habitEditorControllerProvider` | existing | draft gains `reminderOn` / `reminderTime`; `isDirty` covers them (AC18) |
| `checkInRepositoryProvider`, `habitRepositoryProvider`, `clockProvider` | existing | reused as is, in both isolates |

Planning uses `clockProvider.now()` (no `DateTime.now()` outside `core/time`). The only other time API is `tz.TZDateTime` in the data scheduler, built from a `LocalDate` + `LocalTime`.

## New dependencies

| Package | Why | Alternatives |
|---|---|---|
| `flutter_local_notifications` | scheduled local notifications, actions with a background isolate handler, boot rescheduling, channel, `areNotificationsEnabled` / `requestNotificationsPermission` | already chosen in tech-stack.md; `awesome_notifications` is heavier and not chosen |
| `timezone` | `TZDateTime` for `zonedSchedule` in local wall-clock time | required by the plugin's API |
| `flutter_timezone` | the device's IANA zone, read at start and on resume | already listed in tech-stack.md; no alternative without native code |

All three are already listed in tech-stack.md; they are installed now with caret ranges (latest stable at implementation). Android adds `coreLibraryDesugaring` (`com.android.tools:desugar_jdk_libs`), which the plugin needs. **`permission_handler` is not added.** The plugin already opens the notification settings; the one call left (rationale check) is a few lines of Kotlin in `MainActivity`.

## Test plan

| AC | Test type | Test file |
|---|---|---|
| AC1 | widget | `test/features/habits/presentation/habit_form_screen_test.dart` (New: switch off, no time; on → "08:00"); `test/features/habits/domain/habit_draft_test.dart` |
| AC2 | application + widget | `test/features/habits/application/habit_editor_controller_test.dart` (07:30 reopens on; off + save → `reminderTime == null`); `test/features/reminders/application/reminder_sync_test.dart` (no pending after save off) |
| AC3 | unit, table-driven | `test/features/reminders/domain/reminder_planner_test.dart` (schedule, start date, reminder, archived, absent = deleted, check-ins, now before/at/after time, horizon, cap, month/year boundary) |
| AC4 | unit, table-driven | `test/features/reminders/domain/reminder_planner_test.dart` (body vs `StreakCalculator` at-risk per date, shield exhausted → streak 0 → normal) |
| AC5 | unit + application | `reminder_planner_test.dart` (Mon/Wed/Fri 08:00); `reminder_sync_test.dart` (fake scheduler holds exactly those dates) |
| AC6 | unit + application | `test/features/reminders/domain/reminder_reconciliation_test.dart` (check-in cancels pending and shown; undo before time re-adds); `reminder_sync_test.dart` (toggle via `CheckInActions` → fake scheduler updated) |
| AC7 | application + data | `test/features/reminders/application/reminder_actions_test.dart` (markDone records on the payload date, reconciles); `test/features/checkins/data/drift_check_in_repository_test.dart` (`markDone`); `test/features/reminders/data/local_notifications_scheduler_test.dart` (action has `showsUserInterface: false`, `cancelNotification: true`); manual device check: app stays closed, Today updates when open |
| AC8 | application, table-driven | `reminder_actions_test.dart` (date older than 7 days, archived, deleted, already checked → no write / no change) |
| AC9 | unit + application | `reminder_reconciliation_test.dart` (archived / absent habit → pending and shown cancelled); `reminder_sync_test.dart` (archive, delete, restore through `HabitActions`) |
| AC10 | application | `reminder_sync_test.dart` (edit time and schedule through `HabitEditorController.save` → pending follows) |
| AC11 | manual (device) + config test | manual: reboot and `adb install -r` with pending reminders; `test/android/manifest_test.dart` parses the manifest for the boot receiver, its intent filters and `RECEIVE_BOOT_COMPLETED` |
| AC12 | data + application | `local_notifications_scheduler_test.dart` (wall-clock 08:00 in `tz.local` after switching `tz.setLocalLocation`); `reminder_sync_test.dart` (resume triggers resync); manual time zone change on device |
| AC13 | data + app | `test/features/reminders/data/notification_copy_test.dart` (title = name, both bodies, pt and en); `local_notifications_scheduler_test.dart` (payload, channel, icon); `test/app/app_test.dart` (body tap response → Today) |
| AC14 | widget | `habit_form_screen_test.dart` with fake gateway: switch on → `request()` called; `denied` → hint + "Permitir"; `blocked` → "Abrir configurações"; Save still enabled and persists |
| AC15 | widget | `habit_form_screen_test.dart`: gateway flips to `granted`, simulate `AppLifecycleState.resumed` → hint gone |
| AC16 | widget | `test/features/habits/presentation/habit_detail_screen_test.dart` ("Seg, Qua, Sex · lembrete às 07:30" / "Seg, Qua, Sex"; archived: no reminder part) |
| AC17 | widget | `test/features/habits/presentation/widgets/metrics_insight_card_test.dart`, `metrics_screen_test.dart` |
| AC18 | widget | `habit_form_screen_test.dart` (only the reminder changed → back → "Descartar alterações?") |
| AC19 | data + migration | `test/core/db/migration_test.dart` (v1/v2/v3 → v4, v3 habit gets null); `test/features/habits/data/habit_mapper_test.dart`, `drift_habit_repository_test.dart`; `test/core/db/converters_test.dart`; `test/core/time/local_time_test.dart` |
| AC20 | unit + tool + widget | `test/tool/check_arb_parity_test.dart` (existing); `notification_copy_test.dart` (en device → en copy); en-US smoke for the form and detail |
| AC21 | widget (a11y) | `test/features/habits/presentation/accessibility_test.dart` (labels "Ativar lembrete", "Horário do lembrete, 08:00", hint action; `meetsGuideline(androidTapTargetGuideline)`); `habit_detail_accessibility_test.dart` |

Test helpers: `test/helpers/fake_reminders.dart` (`FakeReminderScheduler` keeping pending/shown in memory, `FakeNotificationAccessGateway`), added to the default overrides in `pump_app.dart` / `provider_helpers.dart`, so existing app tests never touch the plugin. Domain tests pin `now` with `FakeClock`, including a DST date.

## Risks and mitigations

- **Background isolate and open app (AC7):** the plugin may deliver the action to the background isolate while the app is open. Mitigation: shared drift isolate (`shareAcrossIsolates: true`) so main-isolate streams emit, and one handler for both callbacks. drift's docs note the shared instance is found through `IsolateNameServer` and may not connect isolates of independent Flutter engines, which the plugin's background engine can be; so `ReminderSync`'s resume hook also invalidates `checkInsProvider`, and the T33 device check confirms the open-app case.
- **Horizon:** one-shot notifications stop after 14 days without opening the app. Accepted: any app start, resume, check-in or midnight extends it. A background worker (WorkManager) would need a new dependency and an ADR; revisit if users report it.
- **Alarm limits:** some OEMs cap an app at about 500 alarms, and the plugin rewrites its stored list on each schedule. Mitigation: cap of 300, nearest first, and a diff that schedules only what changed.
- **Id collisions:** ids are hashes. Probing keeps them unique within a plan, and reconciliation matches by payload, not by id, so a moved id only means one extra cancel and schedule.
- **Concurrent reconciles** (main and background isolate): each reconcile computes the full desired state, and scheduling the same id overwrites, so the result converges; within an isolate runs are serialised.
- **Time zone change (AC12):** a pending notification keeps the absolute instant of the zone it was scheduled in. Mitigation: the payload carries the zone; on resync a pending notification from another zone is cancelled and rescheduled.
- **DST gap** (e.g. 00:30 on a spring-forward day where that hour does not exist): `TZDateTime` moves it forward, so it is never early. Covered by a scheduler test.
- **Permanent denial detection** relies on `shouldShowRequestPermissionRationale`, which is also false before the first request. That is harmless: the switch requests first, and a reminder that is already on implies an earlier request or a revocation in settings, where "Abrir configurações" is the right action.
- **OEM battery savers** may delay or drop inexact alarms. That is out of our control and in line with the spec's "inexact delivery".

## Implementation notes

Where the code differs from the text above (2026-11-03):

- `ReminderPayload` (habit id, date, fingerprint) is a pure value in `reminders/domain/planned_reminder.dart`; `data/reminder_payload.dart` is its JSON codec (`ReminderPayloadCodec`), which also adds `zone`.
- `HabitRepository.create` takes an optional `reminderTime`; `update` requires it (`null` clears it), so a caller cannot drop a reminder by omission.
- `ReminderSync` listens to `completedDatesProvider` (which keeps `checkInsProvider` alive) and reads its inputs straight from the repositories: a provider's `.future` can still return the previous value right after its listener fires, and pauses when nothing listens (the background container).
- Extra providers in `reminder_providers.dart`: `localNotificationsSchedulerProvider` (the concrete plugin scheduler), `timeZoneRefresherProvider` (overridable, counted in tests) and `localTimeZoneProvider` (run once; `ReminderSync` waits for it, so nothing is planned in the default UTC zone). `reminder_startup.dart` (`reminderStartupProvider`, watched by `HabloomApp`) initialises the plugin, recreates the channel and handles a cold-start tap.
- `ReminderActions.markDone` takes the raw payload string; `handleResponse({actionId, payload})` takes plain values, so `application/` does not depend on the plugin's response type outside the startup and the background handler.
- `HabloomApp` is a `ConsumerStatefulWidget`: it subscribes to `openTodayRequests` in `initState`, before the startup can emit a cold-start tap.
- `android/app/src/main/res/raw/keep.xml` keeps `ic_stat_habloom` in release builds (the plugin README warns resource shrinking drops it).
- `habitSubtitle` on an archived habit is the schedule only; the separate "Arquivado" line stays as before.
