# 006. Reminders

- **Status:** Done
- **Roadmap:** Phase 1, row 006 ([roadmap](../../product/roadmap.md)); feature [F6. Reminders](../../product/features.md#f6-reminders)
- **Related ADRs:** [0002](../../adr/0002-local-first-drift.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

A habit only grows if the user remembers to do it. Today the app is silent until the user opens it. This spec lets the user set an optional reminder time per habit, so the phone shows a local notification on the habit's scheduled days, and lets the user check in straight from that notification. It also asks for the notification permission at the moment it is needed and explains what to do when it is denied.

## User stories

- As a user, I want to turn on a reminder for a habit and pick a time so that my phone reminds me to do it.
- As a user, I want reminders only on the days the habit is scheduled so that I am not reminded on free days.
- As a user, I want no reminder for a habit I already checked so that the app does not nag me for nothing.
- As a user, I want to mark the habit as done from the notification so that checking in takes one tap.
- As a user, I want the notification to tell me when my streak is at risk so that I know today matters more.
- As a user, I want to change or turn off a reminder later so that it follows my routine.
- As a user, I want to see the reminder time on the habit detail so that I know when I will be reminded.

## Scope

**In:**
- Optional reminder time per habit (one time per habit), stored with the habit.
- "Lembrete" row in New habit / Edit habit: on/off switch and time picker.
- Local notifications on the habit's scheduled days at the reminder time (inexact delivery), one per habit.
- At-risk variant of the notification body.
- "Marcar como feito" action on the notification, which records the check-in without opening the app.
- Notification permission request (Android 13+) when the user turns a reminder on, and a denied state with a way to open the system settings.
- Reminder time in the Habit detail subtitle.
- Metrics insight (spec 005): closing line suggests a reminder when the named habit has none.
- Keeping reminders correct after: editing the habit, archiving / restoring / deleting it, a check-in or undo (from any screen or from the notification), device restart, app update, time zone or clock change.

**Out:**
- More than one reminder time per habit, or different times per weekday.
- Exact alarms (Android 14+ restricts them; see F6).
- Global settings screen, global mute, quiet hours.
- Reminder time on the Today card.
- Grouping several habits into one notification (Android may still stack them visually in the tray).
- Smart or adaptive reminders; insights in notifications.
- A button in the Metrics insight that sets the reminder; the insight only suggests.
- Onboarding permission screen (spec 008; it reuses the permission flow from this spec).
- Push / server notifications; iOS-specific behaviour (iOS release is Phase 2).

## Rules and behaviour

### Reminder field

| Field | Rule |
|---|---|
| Reminder | Optional. Off, or a local time of day `HH:mm` (minute precision). |
| Default on New habit | Off. Turning the switch on fills the time with **08:00**. |
| Edit habit | Shows the saved state. Toggling the switch off and on inside the same form keeps the chosen time; saving with the switch off clears the reminder. |

- Changing only the reminder counts as an unsaved change (the discard dialog from spec 001 applies).

### When a reminder fires

A habit gets a notification at its reminder time on a local date when all are true:
- the reminder is on;
- the habit is not archived and not deleted;
- the date is a **scheduled day** of the habit (schedule + start date);
- there is no check-in for that habit on that date.

- The time is **local wall-clock time**: after a time zone change, 08:00 still means 08:00 on the device's current clock.
- Delivery is **inexact**: the system may deliver it some minutes late. It is never delivered before the reminder time.
- A reminder whose time already passed today when it is saved starts on the next scheduled day.
- A habit created today with a reminder later today fires today (today is its start date, so it is a scheduled day).
- Each habit gets its own notification; two habits with the same time produce two notifications.

### Notification content

- Title: the habit name (e.g. "Caminhar 15 minutos").
- Body:
  - **at risk** on that date (the habit would show "streak at risk" on that day, per spec 002): "Sua sequência está em risco. Um check-in hoje salva ela."
  - otherwise: "Hora de cuidar do seu hábito."
- The at-risk state is evaluated for the notification's date from the check-ins known when the notification is planned, assuming no new check-ins until then. Any later check-in or undo re-plans the habit's notifications, so the body stays correct.
- Small icon: the app's monochrome stroke icon. No emoji.
- Tapping the notification body opens the app on Today and dismisses the notification.
- Notification channel shown in system settings: "Lembretes de hábitos" / "Avisos no horário que você escolheu para cada hábito."

### "Marcar como feito" action

- Each notification has one action button, "Marcar como feito".
- Tapping it records a check-in for that habit on the **notification's date** (the scheduled day it was for), without opening the app, and dismisses the notification.
- It follows the check-in rules of spec 002: it only records when that date is still editable (today or the previous 7 days) and the habit is still active (not archived, not deleted). Otherwise it only dismisses the notification.
- If the habit is already checked on that date, it changes nothing and dismisses the notification.
- Streaks, shield, garden and metrics derive from the new check-in as with any other check-in. If the app is open, Today, Habit detail, Agenda and Metrics reflect it without a restart.

### Keeping reminders in sync

- Saving a habit (name, schedule, reminder) updates its future notifications at once.
- Archiving or deleting a habit cancels its notifications and removes any shown one from the tray; restoring an archived habit with a reminder turns them back on.
- A check-in on a date cancels that date's notification for the habit and removes it from the tray if already shown; undoing it before the reminder time restores that date's notification. This holds for check-ins from Today, Habit detail, the Agenda and the notification action.
- After a device restart or an app update, pending reminders keep firing on schedule without the user opening the app.
- After a time zone or clock change, reminders follow the new local time at the latest on the next app start.
- Opening the app re-plans all reminders, so a lost schedule heals itself.

### Permission

- Android 13+ needs the notification permission. It is requested when the user turns a reminder switch on and the permission is not granted, not at app start.
- **Granted:** nothing else is shown.
- **Denied (can ask again):** the switch stays on and the reminder can be saved; a hint below the row explains the reminder will not show, with the action "Permitir" to ask again.
- **Denied permanently, or notifications turned off for the app:** same hint; the action "Abrir configurações" opens the app's notification settings.
- When the user comes back from system settings with notifications allowed, the hint disappears.
- On Android 12 and below no runtime request is needed; if notifications are turned off for the app, the same hint with "Abrir configurações" is shown.

### Metrics insight (change to spec 005)

- When the habit named by "Ponto de atenção" has **no reminder**, the closing line is "Que tal um lembrete nesse dia?".
- When it has a reminder, the closing line stays "Que tal planejar esse dia com mais carinho?".
- The insight selection rules of spec 005 do not change.

## UX

Design canvas: [Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79), artboards **Novo hábito** (`NovoHabito`, "Lembrete" row) and **Hábito** (`Habito`, subtitle "Todos os dias · lembrete às 21:00"). Differences from the artboard: the reminder is off by default and the time field is hidden while it is off.

### New habit / Edit habit

- New row below "Frequência", above the shield info card.
- Label "Lembrete"; switch with accessible name "Ativar lembrete".
- Off: helper "Sem lembrete".
- On: a time field showing the time in the device's time format (e.g. "08:00"), accessible name "Horário do lembrete, 08:00"; tapping it opens the system time picker. Helper "Nos dias programados do hábito."
- Permission hint (warm attention style, bell-off stroke icon): "As notificações estão desativadas. Sem elas, o lembrete não aparece." with the action "Permitir" or "Abrir configurações".

### Habit detail

- Subtitle: schedule summary, then " · lembrete às 07:30" when the reminder is on (e.g. "Seg, Qua, Sex · lembrete às 07:30"). No reminder part when off.
- Archived habits show "Arquivado" as today, with no reminder part.

### Notification

- Title: habit name.
- Body: "Hora de cuidar do seu hábito." or, at risk, "Sua sequência está em risco. Um check-in hoje salva ela."
- Action: "Marcar como feito".

### Metrics

- Insight closing line: "Que tal um lembrete nesse dia?" (habit without reminder) or "Que tal planejar esse dia com mais carinho?" (habit with reminder).

All touch targets at least 48×48 dp; switch, time field and hint action have accessible labels; no emoji.

## Acceptance criteria

- [x] AC1: Given New habit, then the "Lembrete" switch is off and no time is shown; when the user turns it on, then the time field shows 08:00.
- [x] AC2: Given a habit saved with a reminder at 07:30, when the user reopens Edit habit, then the switch is on with 07:30; when the user turns it off and saves, then the habit has no reminder and no pending notifications.
- [x] AC3 (domain, table-tested): given a habit's schedule, start date, reminder, archive/delete state, check-ins and a "now", the planned reminders are exactly the scheduled days at the reminder time from now on, skipping dates that have a check-in and today when the time has passed, and none when the reminder is off or the habit is archived or deleted.
- [x] AC4 (domain, table-tested): each planned reminder's body is the at-risk variant exactly when the habit is at risk on that date (spec 002 rules, no new check-ins assumed), and the normal body otherwise, including after the shield is exhausted (streak 0, normal body).
- [x] AC5: Given a habit scheduled Mon/Wed/Fri with a reminder at 08:00, then notifications are pending for the coming Mon/Wed/Fri at 08:00 and none for other weekdays.
- [x] AC6: Given a habit with a reminder later today, when the user checks it in (Today, Habit detail or Agenda), then today's notification is cancelled, or removed from the tray if shown; when the user undoes the check-in before the time, then today's notification is pending again.
- [x] AC7: Given a shown notification, when the user taps "Marcar como feito", then a check-in exists for that habit on the notification's date, the notification is dismissed, the app does not open, and Today shows the habit as done when opened (or at once if already open).
- [x] AC8: Given a notification for a date outside the editable window, or for a habit since archived or deleted, when the user taps "Marcar como feito", then no check-in is recorded and the notification is dismissed; given the habit already checked on that date, then nothing changes.
- [x] AC9: Given a habit with a reminder, when it is archived or deleted, then it has no pending or shown notifications; when an archived habit is restored, then its notifications are pending again.
- [x] AC10: Given a habit whose reminder time or schedule is edited and saved, then its pending notifications follow the new values.
- [x] AC11: Given pending reminders, when the device restarts or the app is updated, then the reminders still fire on schedule without opening the app.
- [x] AC12: Given a reminder at 08:00 and a time zone change, then after the next app start at the latest the notification is at 08:00 of the new local time.
- [x] AC13: When a notification is shown, then its title is the habit name, its body is the normal or at-risk text, and tapping it opens the app on Today.
- [x] AC14: Given Android 13+ without the permission, when the user turns a reminder on, then the system permission dialog is shown; if denied, then the hint with "Permitir" (or "Abrir configurações" when permanently denied) is shown under the row and the reminder can still be saved.
- [x] AC15: Given the permission hint, when the user enables notifications in system settings and returns to the form, then the hint disappears.
- [x] AC16: Given a habit with a reminder at 07:30 scheduled Mon/Wed/Fri, then Habit detail's subtitle reads "Seg, Qua, Sex · lembrete às 07:30"; without a reminder, only "Seg, Qua, Sex".
- [x] AC17: Given the Metrics insight names a habit without a reminder, then the closing line is "Que tal um lembrete nesse dia?"; for a habit with a reminder, "Que tal planejar esse dia com mais carinho?".
- [x] AC18: Changing only the reminder in Edit habit and closing asks "Descartar alterações?".
- [x] AC19: The reminder is stored with the habit; the schema version is bumped with a migration and a migration test; existing habits migrate with no reminder.
- [x] AC20: All new strings (form, hint, notification, action, channel, insight line) exist in pt-BR and en-US; with the device in English, the notification and screens use en-US copy.
- [x] AC21: The switch, time field and hint action have accessible labels and targets ≥ 48 dp.

## Open questions

None. Resolved on 2026-11-03:

- OQ1: A date that already has a check-in gets no notification; a check-in removes the shown notification; undo before the time restores it.
- OQ2: At-risk body variant: "Sua sequência está em risco. Um check-in hoje salva ela."
- OQ3: The notification has a "Marcar como feito" action that checks in without opening the app.
- OQ4: Default reminder time 08:00; the switch is off on New habit.
- OQ5: No reminder time on the Today card.
- OQ6: One notification per habit, no grouping.
- OQ7: The Metrics insight suggests a reminder ("Que tal um lembrete nesse dia?") when the habit has none.
- OQ8: "Marcar como feito" records the check-in on the notification's date if it is still editable; otherwise it only dismisses.

## Changelog

- 2026-11-03: created; open questions OQ1–OQ8 resolved with the product owner; approved.
- 2026-11-03: `/verify 006`: quality gate green (1144 tests); AC1–AC6, AC8–AC10, AC13 and AC15–AC21 proven by automated tests.
- 2026-11-03: device check (T33) confirmed by the product owner on a phone, covering AC7, AC11, AC12 and AC14; marked Done.
