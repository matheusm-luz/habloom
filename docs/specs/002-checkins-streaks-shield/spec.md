# 002. Check-ins, streaks and shield

- **Status:** Done
- **Roadmap:** Phase 1, row 002 ([roadmap](../../product/roadmap.md)); features [F1. Daily habits](../../product/features.md#f1-daily-habits), [F2. Streak](../../product/features.md#f2-streak), [F3. Shield rule](../../product/features.md#f3-shield-rule)
- **Related ADRs:** [0002](../../adr/0002-local-first-drift.md), [0004](../../adr/0004-feature-first-architecture.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Spec 001 lets users create habits and see what is expected today, but they cannot yet record that they did it. This spec adds the check-in, the core loop of the app: tap to mark a habit done, watch the day's progress ring fill, and see each habit's streak grow. The shield rule makes the streak forgiving (a bad day does not wipe out weeks of effort), and the "streak at risk" warning tells the user when the shield is being used, so they come back before the streak is lost.

## User stories

- As a user, I want to tap a habit on Today to mark it done so that my progress is recorded.
- As a user, I want to undo a check-in I made by mistake today.
- As a user, I want to see how many of today's habits I have done so that I know how close I am to completing the day.
- As a user, I want to see each habit's streak so that I feel the reward of consistency.
- As a user, I want one missed day not to destroy a long streak, and I want the tolerance to grow as the habit becomes stronger.
- As a user, I want to be warned when a streak is at risk so that I can save it today.

## Scope

**In:**
- Check-in data persisted locally (sync-ready conventions from the [data model](../../architecture/data-model.md)).
- Check-in toggle on each habit card of Today ("Seus hábitos"), for today only.
- Streak engine as pure rules: streak, best streak, shield size, shield level, at-risk state, misses left before reset. Derived from check-ins, never stored ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)).
- The rule for which past days may be edited (the engine and data accept past-day edits within the window; see Rules).
- Today: daily progress card (ring + headline), streak label on each card, at-risk notice on each card.

**Out:**
- UI to edit past days: comes with Habit detail (spec 003) and Agenda (spec 004), using the window defined here.
- Best streak and shield level display (spec 003, Habit detail). They are computed and tested here.
- Garden levels and the Agenda (spec 004); metrics and completion rates (spec 005).
- Quantity / timer habits (Phase 2): a check-in is binary.
- Reminders (spec 006).

## Rules and behaviour

Terms follow the [glossary](../../product/glossary.md).

### Check-in

- A check-in records that a habit was completed on a **LocalDate**: the local date from the app clock at the moment of the tap. `completed_at` (UTC instant) is kept for auditing only.
- At most one live check-in per habit per date.
- Toggle on Today: tapping the circle of an unchecked habit creates today's check-in; tapping it again removes it (soft delete, per the data model). Checking again restores it.
- Only habits in "Seus hábitos" (scheduled today) have the toggle. Habits under "Outros dias" and "Arquivados" do not.
- If the app stays open across midnight, the toggle applies to the new date; check-ins of the previous day are untouched.

### Editable days

- A check-in can be created or removed for today and for the previous **7** days (today − 1 … today − 7), only on dates that are scheduled days of the habit.
- Dates before the habit's start date, dates in the future and dates older than the window cannot be edited.
- Spec 002 enforces this rule in the domain; the UI that uses it arrives in specs 003/004.

### Which days count

- Only **scheduled days** count: days on the habit's schedule, on or after its start date, up to today.
- The current schedule applies to the whole history (MVP rule, see data model). Check-ins on dates that are no longer scheduled are kept but ignored by the streak engine.
- Check-ins dated after today (e.g. after a time zone change) are ignored until that date is reached.
- **Today** counts as completed if it has a check-in; otherwise it is neither completed nor a miss.

### Shield

| Current streak | Shield size (consecutive misses that reset) | Shield level |
|---|---|---|
| 0 | none (nothing to protect) | none |
| 1–20 | 2 | `sprouting` |
| 21–65 | 3 | `growing` |
| 66+ | 4 | `formed` ("Hábito formado") |

Because misses never change the streak value, the shield size during a run of misses is the one of the streak reached before the run. This settles the open question in ADR 0006 (both readings give the same result).

### Streak algorithm

Walk the habit's scheduled days in order, from the start date to yesterday, then today if it is checked. Start with `streak = 0`, `misses = 0`, `best = 0`.

- **Completed day:** `streak += 1`, `misses = 0`, `best = max(best, streak)`.
- **Missed day** (past scheduled day without check-in):
  - if `streak = 0`: nothing changes;
  - else `misses += 1`; if `misses = shield(streak)` then `streak = 0`, `misses = 0`.

Results:
- **Streak** = `streak`. **Best streak** = `best` (never lower than the streak).
- **At risk** = `streak > 0` and `misses > 0` (the shield is in use). Checking in today clears it.
- **Misses left** = `shield(streak) − misses` when at risk: the number of further misses that resets the streak (≥ 1).

Example (shield 2): done, done, miss → streak 2, at risk, 1 miss left; a second consecutive miss → streak 0. Done, miss, done → streak 2 (the miss is tolerated, does not count).

### Archive

Archived habits keep their check-ins and have no toggle. Archiving does not pause the streak: scheduled days that pass while the habit is archived count as misses, so a restored habit may show streak 0. Best streak is kept.

### Daily progress

- Daily progress for today = habits in "Seus hábitos" with a check-in today / habits in "Seus hábitos".
- Archived and deleted habits, and habits not scheduled today, are not counted.

## UX

Design canvas: [Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79), artboard **Hoje** (`Main`).

### Daily progress card

- Shown above "Seus hábitos" when at least one habit is scheduled today; hidden in the "Nenhum hábito ainda" and "Dia livre" empty states.
- Ring with "feitos/total" in the center (screen readers: "Progresso do dia: 2 de 5 hábitos feitos").
- Headline and subline:

| State | Headline | Subline |
|---|---|---|
| none done | "Um novo dia para crescer" | "Faltam N hábitos para completar o dia." ("Falta 1 hábito …" when 1) |
| some done | "Você está quase lá" | same as above |
| all done | "Dia completo! Você ficou 1% melhor hoje." | "Cada dia completo faz seu jardim crescer." |

### Habit card (in "Seus hábitos")

- Check circle on the right (48×48 dp target): empty outline when not done, filled primary with a check mark when done. Accessible: toggle button, label "Marcar como feito: <nome>" / "Desmarcar: <nome>", state announced as checked/unchecked.
- Under the name, the streak label:
  - streak 0: "Comece hoje sua sequência" (muted, no flame);
  - streak 1: flame + "1 dia seguido";
  - streak N: flame + "N dias seguidos".
- The streak label updates as soon as the circle is tapped (today's check-in counts at once).
- At-risk notice (warning style, inside the card, below the row), only while at risk:
  - 1 miss left: "Sequência em risco: faça hoje para não perder seus N dias." ("… seu 1 dia." when N is 1)
  - more than 1 miss left: "Sequência em risco: você perdeu o último dia. Faça hoje para proteger seus N dias." ("… seu 1 dia." when N is 1)
- Section hint next to "Seus hábitos": "Toque no círculo para marcar".
- Tapping the rest of the card still opens Edit habit (Habit detail is spec 003).

### Header

The header streak pill of the design ("12 dias") is not built in 002; it may be revisited with Metrics (spec 005).

### Feedback

- Every check-in gives a light haptic; the circle and the ring animate their change.
- **Day complete:** when the check-in makes today's progress reach all habits, a short celebration plays on the progress card (about 1–2 seconds, non-blocking, no sound, no emoji). It plays once per transition to complete: unchecking and checking again replays it, opening the app on an already complete day does not.
- With the system "reduce motion" / "remove animations" setting on, animations are replaced by an instant change; the haptic stays.

No emoji; stroke icons only (the flame is the one filled accent icon already in the design and theme).

## Acceptance criteria

- [x] AC1: Given a habit scheduled today without a check-in, when the user taps its circle, then the circle shows done, a check-in exists for (habit, today), and the progress ring and the streak label update at once.
- [x] AC2: Given a habit checked today, when the user taps its circle again, then it shows not done, the check-in is soft-deleted, and ring and streak return to their previous values; tapping again restores it without creating a duplicate live check-in.
- [x] AC3: Habits under "Outros dias" and "Arquivados" have no check-in toggle.
- [x] AC4: Given the app open at 23:59 with a habit checked, when the clock moves past midnight, then the habit shows not done for the new day and yesterday's check-in is kept.
- [x] AC5: Given 5 habits scheduled today and 2 checked, then the ring shows "2/5", the headline "Você está quase lá" and "Faltam 3 hábitos para completar o dia."; with 0 checked "Um novo dia para crescer"; with 5 checked "Dia completo! Você ficou 1% melhor hoje.".
- [x] AC6: Given no habit scheduled today, then the progress card is not shown.
- [x] AC7 (engine, table-tested): with shield 2, the sequences done·done·miss → streak 2, at risk, 1 miss left; done·done·miss·miss → streak 0, not at risk; done·miss·done → streak 2, not at risk.
- [x] AC8 (engine): a streak of 21 tolerates 2 consecutive misses and resets on the 3rd; a streak of 66 tolerates 3 and resets on the 4th; boundaries 20/21 and 65/66 are tested.
- [x] AC9 (engine): non-scheduled days, days before the start date, check-ins on non-scheduled dates and check-ins dated after today do not affect the streak.
- [x] AC10 (engine): today without a check-in is never a miss; today with a check-in adds 1 to the streak.
- [x] AC11 (engine): best streak is the highest streak reached in the history and is never lower than the current streak, including after a reset.
- [x] AC12 (engine): changing a habit's schedule recomputes the streak over the whole history with the new schedule.
- [x] AC13 (engine): editing is allowed for today and the previous 7 days (today − 1 … today − 7) on scheduled dates on or after the start date, and refused for older, future, pre-start or non-scheduled dates.
- [x] AC14: Given a habit at risk with 1 miss left, then its card shows "Sequência em risco: faça hoje para não perder seus N dias."; with more misses left, the "proteger" variant; after checking in today, the notice disappears.
- [x] AC15: The streak label shows "Comece hoje sua sequência" for 0, "1 dia seguido" for 1 and "N dias seguidos" otherwise, with the flame only when the streak is above 0.
- [x] AC16: The check circle has a 48×48 dp target, the labels "Marcar como feito: <nome>" / "Desmarcar: <nome>", and announces its checked state.
- [x] AC17: Check-ins are stored with UUIDv7 ids, `created_at` / `updated_at` / `deleted_at`, the LocalDate and `completed_at`; one live check-in per (habit, date); the schema version is bumped with a migration and a migration test.
- [x] AC18: Given 3 habits scheduled today and 2 checked, when the user checks the third, then the day-complete celebration plays once; opening Today on an already complete day does not play it; with reduce motion on, no animation runs.
- [x] AC19: Given an archived habit with streak 5 whose scheduled days pass while archived until the shield is exhausted, when it is restored, then its streak is 0 and its best streak is still 5.
- [x] AC20: All new strings exist in pt-BR and en-US, with correct plural forms.

## Open questions

None. Resolved on 2026-10-18:

- OQ1: The header streak pill is not built in 002 (revisit with spec 005).
- OQ2: Past-day editing window is today plus the previous 7 days; the UI comes in specs 003/004.
- OQ3: Archiving does not pause the streak; archived scheduled days count as misses.
- OQ4: Habits under "Outros dias" have no check-in toggle.
- OQ5: Two at-risk copy variants, by misses left.
- OQ6: Light haptic on every check-in plus a short day-complete celebration (respecting reduce motion).

## Changelog

- 2026-10-18: created; open questions OQ1–OQ6 resolved with the product owner; approved.
- 2026-10-18 (plan review): AC13 reworded to match *Editable days* (7 calendar days, scheduled dates only); singular "seu 1 dia" added to both at-risk messages.
- 2026-10-27: verified (`/verify 002`): quality gate green, AC1–AC20 proven by tests, emulator check (T28) confirmed by the product owner. Status: Done.
