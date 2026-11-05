# 008. Onboarding

- **Status:** Done
- **Roadmap:** Phase 1, row 008 ([roadmap](../../product/roadmap.md)); feature [F8. Onboarding](../../product/features.md#f8-onboarding)
- **Related ADRs:** [0002](../../adr/0002-local-first-drift.md), [0005](../../adr/0005-no-auth-in-mvp-supabase-later.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

A first-time user lands on an empty Today screen with no idea what makes Habloom different: the 1% idea, the streak and the forgiving shield. Without a first habit there is nothing to check in, and without the notification permission reminders (spec 006) never show. This spec adds a short first-run flow that explains the idea in two screens, helps the user create a first habit, and asks for the notification permission at a moment that makes sense, then hands over to Today. It must never get in the way of people who already have data.

## User stories

- As a new user, I want a short explanation of the 1% idea so that I understand why the app exists.
- As a new user, I want to understand how the streak and the shield work so that a missed day does not discourage me.
- As a new user, I want to create my first habit right away so that the app is useful from the first minute.
- As a new user, I want to choose whether to allow notifications, knowing why they are asked for, so that reminders work if I want them.
- As a new user, I want to skip the flow so that I can explore on my own.
- As a returning user (app update, restored backup), I want to never see the onboarding again so that I go straight to my habits.

## Scope

**In:**
- First-run flow shown before Today, with these steps in order:
  1. **Welcome**: the 1% idea.
  2. **Streak and shield**: how the flame and the shield work.
  3. **First habit**: create a habit with the existing New habit form (spec 001, including the reminder row of spec 006), or skip.
  4. **Notifications**: explain reminders and request the permission (Android 13+ only, and only when not granted yet).
- Step indicator, "Pular" on the explanation steps, back navigation between steps.
- Remembering on the device that onboarding is done, so it shows only once.
- Not showing it to users who already have data (app update from an earlier version, Auto Backup restore).

**Out:**
- User name and a personalised greeting (spec 001 OQ2 stays: no name).
- Habit templates / suggested habits list (Phase 2).
- Importing a backup from inside the onboarding (the Backup screen of spec 007 stays the way to restore).
- Replaying the onboarding from settings or a help screen.
- Animations beyond standard page transitions; illustrations other than stroke icons and existing garden visuals.
- Account creation or sign-in (ADR 0005).
- Choosing language, theme or first weekday.
- Analytics on onboarding completion (no analytics in MVP).

## Rules and behaviour

### When the onboarding shows

- On app start, the onboarding shows instead of Today when onboarding has not been marked done on this device and either:
  - the onboarding is **in progress** (the user started it earlier and left mid-flow): it resumes at the step where the user left;
  - or it has not started and the database has **no habits at all** (no row, in any state: active, archived or deleted): it starts at Welcome.
- If it has not started, onboarding is not marked done and there is at least one habit row (user updating from a version without onboarding, or a database restored by Auto Backup), the app marks it done silently and opens Today.
- Opening the app from a notification (spec 006) never shows the onboarding.
- Once marked done, it never shows again on this device, even if the user later deletes every habit.

### Marking it done

Onboarding is marked done when the user:
- finishes the last step;
- taps "Pular" on any step;
- saves the first habit and no notification step follows (see Notifications).

- Leaving the app mid-flow (home button, app killed) does **not** mark it done. The app remembers the current step; the next start resumes there:
  - on Welcome or Streak and shield: that step;
  - on First habit: an empty New habit form (a form not saved is not kept);
  - on Notifications: that step, if its conditions (below) still hold; otherwise the flow ends and Today opens.
- The done flag and the current step are device-local: they are not part of the JSON export (spec 007). They travel with Android Auto Backup because they live in the same database.

### Steps

1. **Welcome**: title, short text, primary button "Começar", "Pular".
2. **Streak and shield**: title, short text about the flame and the 2 / 3 / 4 tolerance (F3, no new rules), primary button "Continuar", "Pular", back to Welcome.
3. **First habit**: opens the New habit form (spec 001 and 006 rules unchanged) with the title "Seu primeiro hábito" and a "Pular por agora" action instead of the close action.
   - Saving creates the habit as usual (start date = today) and goes to the next step.
   - "Pular por agora" goes to the next step without creating a habit.
   - System back goes to the Streak and shield step; the discard dialog of spec 001 applies when the form has changes.
   - If the user turns the reminder on inside the form, the permission flow of spec 006 runs there as usual.
4. **Notifications**: shown only when **all** are true: Android 13+, the permission is not granted, and it was not already requested inside the form in step 3 (remembered across a resume).
   - "Permitir notificações" requests the system permission; whatever the answer, the flow ends.
   - "Agora não" ends the flow without requesting.
   - Denying is not an error: no hint on this screen; the hint of spec 006 shows later in the habit form.
- When the flow ends, the app opens Today (with the new habit, or the Today empty state when skipped). Back from Today does not return to the onboarding.

### Step indicator

- Dots for the steps that will be shown on this device (3 when the Notifications step is skipped, 4 otherwise); the current one is highlighted and announced as "Passo 2 de 4".

## UX

No artboard for onboarding exists in the design canvas ([Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79)). Screens follow the design system (warm light background, `primary` button, stroke icons, no emoji) and reuse the garden visuals of spec 004 (soil → sprout → leaves → flower) as the illustration of growth.

### Welcome

- Illustration: the garden levels in a row (soil, sprout, leaves, flower).
- Title: "1% melhor a cada dia"
- Body: "Pequenas ações, repetidas todos os dias, viram grandes mudanças. O Habloom ajuda você a cuidar delas."
- Primary: "Começar" · Secondary (text button, top right): "Pular"

### Streak and shield

- Illustration: flame and shield stroke icons.
- Title: "Sua sequência cresce com você"
- Body: "Cada dia cumprido aumenta sua sequência. Um dia ruim não apaga tudo: o escudo segura até 1 falta no começo, e fica mais forte com 21 e 66 dias seguidos."
- Primary: "Continuar" · Secondary: "Pular"

### First habit

- The New habit form with the title "Seu primeiro hábito", save button as in spec 001, and "Pular por agora" in the app bar.

### Notifications

- Illustration: bell stroke icon.
- Title: "Quer um lembrete?"
- Body: "Avisamos no horário que você escolher, só nos dias do hábito. Você pode mudar isso quando quiser."
- Primary: "Permitir notificações" · Secondary: "Agora não"

### States

- Small screens (360 × 640 dp) and the largest system font: text scrolls, buttons stay reachable, no overflow.
- All touch targets ≥ 48 dp; illustrations are decorative (excluded from screen readers); step indicator announced as "Passo N de M".

## Acceptance criteria

- [x] AC1: Given a fresh install (no habits, onboarding not done), when the app starts, then the Welcome step shows instead of Today.
- [x] AC2: Given onboarding not done and at least one habit row (active, archived or deleted), when the app starts, then Today opens and onboarding is marked done.
- [x] AC3: Given onboarding done and no habits, when the app starts, then Today opens with its empty state.
- [x] AC4: Given the Welcome step, when the user taps "Começar", then the Streak and shield step shows; back returns to Welcome.
- [x] AC5: Given the Welcome or Streak and shield step, when the user taps "Pular", then Today opens, onboarding is marked done and no permission is requested.
- [x] AC6: Given the First habit step, when the user saves a valid habit, then the habit exists with start date today and the flow moves on (Notifications step or Today).
- [x] AC7: Given the First habit step, when the user taps "Pular por agora", then no habit is created and the flow moves on.
- [x] AC8: Given Android 13+ without the permission and no request made in step 3, then the Notifications step shows; "Permitir notificações" shows the system dialog and then Today opens whatever the answer; "Agora não" opens Today without the dialog.
- [x] AC9: Given the permission already granted, Android 12 or below, or a request already made inside the form in step 3, then the Notifications step is not shown and the step indicator has 3 dots.
- [x] AC10: Given the flow ended, when the user presses back on Today, then the app closes (the onboarding is not in the back stack).
- [x] AC11: Given the user leaves the app on the Streak and shield step, when the app starts again, then the Streak and shield step shows; given they left on First habit with unsaved input, then an empty New habit form shows; given they left on Notifications after creating a habit, then the Notifications step shows if its conditions still hold, otherwise Today opens and onboarding is marked done.
- [x] AC12: Given onboarding done, when the user deletes every habit and restarts the app, then Today opens (no onboarding).
- [x] AC13: Given a notification tap or action (spec 006), then the onboarding is never shown.
- [x] AC14: The onboarding done flag and current step are not in the exported JSON (spec 007), and importing a backup does not change them.
- [x] AC15: The step indicator announces "Passo N de M" with M = the number of steps shown on this device.
- [x] AC16: All new strings exist in pt-BR and en-US; with the device in English, the onboarding uses en-US copy.
- [x] AC17: At 360 × 640 dp and the largest font scale, every step renders without overflow and its buttons are reachable; all targets ≥ 48 dp; illustrations excluded from semantics.

## Open questions

None. Resolved on 2026-11-05:

- OQ1: Two explanation screens: Welcome (1% idea) and Streak and shield.
- OQ2: The First habit step reuses the full New habit form, with "Pular por agora".
- OQ3: A dedicated Notifications step at the end (Android 13+, not granted, not already requested in the form).
- OQ4: Every step can be skipped ("Pular", "Pular por agora", "Agora não").
- OQ5: No "Já tenho um backup" in the onboarding; restoring stays on the Backup screen (spec 007).
- OQ6: Leaving mid-flow resumes at the last step on the next start.
- OQ7: pt-BR copy approved as written.

## Changelog

- 2026-11-05: created; open questions OQ1–OQ7 resolved with the product owner; approved.
- 2026-11-05: implemented; acceptance criteria verified (host tests and device check); done.
