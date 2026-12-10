# 004. Agenda: garden calendar

- **Status:** Done
- **Roadmap:** Phase 1, row 004 ([roadmap](../../product/roadmap.md)); features [F5. Garden agenda](../../product/features.md#f5-garden-agenda), [F1. Daily habits](../../product/features.md#f1-daily-habits) (past-day editing)
- **Related ADRs:** [0004](../../adr/0004-feature-first-architecture.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Today shows one day and Habit detail shows one habit. Users also want to see the shape of a whole month across all their habits: which days were complete, which were half done, which were lost. The Agenda turns each day into a small garden that grows with the day's progress, so a good month literally blooms. Tapping a day shows what was done and missed, and lets the user fix a recent day they forgot to mark.

## User stories

- As a user, I want to see the current month as a garden so that I can tell at a glance how consistent I have been.
- As a user, I want to go back to earlier months so that I can compare and remember my progress.
- As a user, I want to tap a day to see which habits I did and missed that day.
- As a user, I want to mark or unmark a habit on a recent day from the Agenda so that I can fix a day I forgot.
- As a user, I want to see what is scheduled on an upcoming day of this month.
- As a user, I want to see how many flowered days the month has so that I feel the reward.

## Scope

**In:**
- Agenda tab (replaces the placeholder): month header, month navigation, garden calendar, legend, day details card, flowered-days banner.
- Garden level per day, derived from check-ins.
- Past-day editing from the day details, within the spec 002 window.
- Opening Habit detail from a day details row.

**Out:**
- "Melhor mês até agora" comparison between months (spec 005, Metrics).
- Charts, completion rates and insights across habits (spec 005).
- Week view, year view, or a configurable first weekday (Monday first, as in spec 003).
- Garden animations beyond the standard press/selection feedback.
- Notes on days; quantity / timer habits (Phase 2).
- Changes to the streak engine or the editing window (spec 002, reused as is).

## Rules and behaviour

Terms follow the [glossary](../../product/glossary.md). Garden levels and daily progress are derived from check-ins, never stored ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)).

### Habits counted on a date

A habit counts on a date when all are true:

- it is not deleted;
- the date is a scheduled day of the habit (its current schedule, on or after its start date, as in spec 002);
- it is not archived, or the date is before the local date on which it was archived.

So archiving a habit does not change the gardens of the days before it was archived, and an archived habit does not count from that day on. Restoring a habit makes it count on every scheduled day again (as it no longer has an archive date). Check-ins on dates where the habit does not count are ignored.

### Daily progress of a date

- **Total** = habits counted on the date. **Done** = those with a live check-in on the date.
- For today this is the same value as the Today progress ring (spec 002).

### Garden level

| Level | Rule (done / total) |
|---|---|
| `soil` | total = 0, or done = 0 |
| `sprout` | done ≥ 1 and done < half of total |
| `leaves` | done ≥ half of total and done < total |
| `flower` | done = total (total ≥ 1) |

- "Half" is inclusive: 1 of 2 is `leaves`, 2 of 5 is `sprout`, 3 of 5 is `leaves`.
- The thresholds (≥ 1 done, ≥ 1/2, all) are named, tunable constants; changing them changes no stored data.
- **Today** shows its live level (unchecked habits are pending, not missed); it changes as soon as a check-in is made anywhere in the app.
- **Future dates** have no level.

### Months

- The Agenda opens on the current month, with today selected.
- The user can browse from the month of the earliest start date among non-deleted habits (archived included) to the current month. With no habits, only the current month. The previous / next buttons are disabled at the ends.
- Weeks start on Monday (S T Q Q S S D). Leading and trailing cells outside the month are empty (no date).
- If the app stays open across midnight, today's cell, the editable window and today's level follow the new date; the month on screen does not change by itself.
- Returning to the current month selects today. Opening another month selects nothing.

### Day details

- Shows the selected date: title, "done of total" count, and one row per habit counted on that date, in the habits' order (as on Today).
- Row state:
  - **done**: live check-in on the date;
  - **missed**: past date, no check-in;
  - **pending**: today, no check-in;
  - **scheduled**: future date (no state).
- Future dates are selectable and read-only: they list the habits scheduled that day per the current habits (active habits only; archived habits do not count after their archive date) and show "N programados" instead of a count.
- A date with no habit counted shows "Nenhum hábito programado neste dia."

### Editing from day details

- A row's check circle toggles the habit on the selected date when the date is editable for it, per spec 002: today or today − 1 … today − 7, a scheduled day on or after the start date, and the habit not archived. Same toggle rule as Today (create / soft-delete / restore; one live check-in per date), light haptic, no confirmation.
- Outside the window (older dates, future dates, archived habits) the circle only shows the state and is not interactive.
- After a change, the day's count, its garden level, the banner, Today, and Habit detail update at once.
- Tapping the rest of a row opens that habit's Habit detail (read-only for archived habits, spec 003). Back returns to the Agenda with the same month and day selected.

### Flowered-days banner

- Counts the dates of the shown month, up to today, whose level is `flower`.
- Shown for every browsable month, including 0.

## UX

Design canvas: [Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79), artboard **Agenda** (`Agenda`). Differences from the artboard: 4 labelled legend entries instead of a 5-shade ramp; the banner has no "Melhor mês até agora" line; future days are selectable; the day details rows have a check circle and open Habit detail.

Screen, top to bottom (scrolls as one column, bottom navigation stays):

1. **Header:** "Seu jardim de hábitos" (small, muted) above the month and year as the title, e.g. "Outubro de 2026" (en-US "October 2026"). Right: previous / next month buttons (stroke chevrons, 48×48 dp targets, labels "Mês anterior" / "Próximo mês"), disabled at the ends of the range.
2. **Calendar card:** weekday header "S T Q Q S S D"; 7 columns, one cell per date with the day number and the level's look:
   - `soil`: soil tint, no icon;
   - `sprout`: light green tint, sprout stroke icon;
   - `leaves`: medium green tint, leaves stroke icon;
   - `flower`: strong green, the flower accent (the one filled accent icon in this screen, like the flame elsewhere);
   - future: no fill, muted number, thin outline.
   - Today: dashed outline. Selected: solid strong outline (wins over today's).
   - Each date is a button with a target at least 48 dp tall spanning the column width (the visual tile is inset), like the spec 003 grid.
   - Accessible label: full date, then progress and level, e.g. "Quarta, 14 de outubro: 3 de 5 hábitos, folhas"; today prefixed "Hoje, "; a date with no habit: "…: nenhum hábito programado"; future: "…: 4 hábitos programados". Selected state announced.
3. **Legend:** four entries with a swatch and label: "Terra", "Broto", "Folhas", "Flor".
4. **Day details card:**
   - Title: "Hoje, 15 de outubro" for today, otherwise weekday and date, e.g. "Quarta, 14 de outubro".
   - Right: "3 de 5" (past and today); "4 programados" ("1 programado") for future dates; nothing when no habit.
   - Rows: habit icon, name, and a check circle on the right (as Today: empty outline / filled primary with check). Missed rows show the name muted; pending today shows the empty circle. Editable circles are toggle buttons with 48×48 dp targets and the labels "Marcar como feito: <nome>" / "Desmarcar: <nome>"; read-only circles are announced as "cumprido" / "não cumprido" / "pendente". Archived habits show "Arquivado" under the name.
   - Hint under the title when the date has editable rows: "Toque no círculo para marcar".
   - No date selected (another month just opened): "Toque em um dia para ver seus hábitos."
   - No habit on the date: "Nenhum hábito programado neste dia."
5. **Banner** (soft green, flower accent): "7 dias floridos em outubro" ("1 dia florido em outubro", "Nenhum dia florido em outubro ainda"); second line "Cada dia completo faz seu jardim crescer." (reuses the Today copy).

States:
- **No habits at all:** current month in soil, day details shows "Nenhum hábito ainda" and "Comece pequeno: crie seu primeiro hábito e veja ele crescer." (Today's empty copy) with a "Criar hábito" button that opens New habit; no banner.
- **Loading:** no spinner for a local read; content appears when ready.

All touch targets ≥ 48×48 dp; stroke icons only (the flower is the existing accent); no emoji; colors from theme tokens (new level tints become tokens).

## Acceptance criteria

- [x] AC1 (domain, table-tested): garden level is `soil` for 0 of N and 0 of 0, `sprout` for 1 of 3 and 2 of 5, `leaves` for 1 of 2, 3 of 5 and 4 of 5, `flower` for N of N (N ≥ 1).
- [x] AC2 (domain): a habit counts on a date only if it is not deleted, the date is a scheduled day on or after its start date, and it is not archived or the date is before its archive date; check-ins where it does not count are ignored.
- [x] AC3 (domain): for today, done/total equals the Today progress; unchecked habits today are pending, not missed; future dates have no level.
- [x] AC4 (domain): a month grid is Monday first, has one cell per date of the month plus empty leading/trailing cells, and the flowered-days count includes only `flower` dates up to today.
- [x] AC5: Given the Agenda tab, when it opens, then the current month is shown with today selected and outlined, and each past date shows the look of its level.
- [x] AC6: Given a first habit started in August and today in October, then the user can go back to August and not before, and not forward past October; the buttons are disabled at the ends. With no habits, both are disabled.
- [x] AC7: Given a past date with 3 of 5 habits done, when the user taps it, then the day details show the weekday and date, "3 de 5" and the five habits, done ones checked and missed ones muted.
- [x] AC8: Given yesterday with a scheduled habit unchecked, when the user taps its circle in the day details, then a check-in exists for that date, the count, the cell's level and the banner update at once, and Today and Habit detail reflect it; tapping again soft-deletes it.
- [x] AC9: Dates older than 7 days, future dates, and archived habits cannot be changed from the Agenda (their circles are not buttons).
- [x] AC10: Given a future date of the current month, when the user taps it, then the day details list the habits scheduled that day with "N programados" and nothing can be marked.
- [x] AC11: Given a habit archived on the 10th, then it counts on scheduled dates before the 10th (shown with "Arquivado", read-only) and not from the 10th on; after restoring it, it counts on all its scheduled dates.
- [x] AC12: When the user taps the name area of a row, then that habit's Habit detail opens; back returns to the Agenda with the same month and day selected.
- [x] AC13: Given a month with 7 `flower` dates up to today, then the banner reads "7 dias floridos em <mês>"; with 1, "1 dia florido em <mês>"; with 0, "Nenhum dia florido em <mês> ainda".
- [x] AC14: Given the app open on the Agenda at 23:59, when the clock passes midnight, then today's outline, the editable window and today's level follow the new date.
- [x] AC15: Given no habits, then the empty state with "Criar hábito" is shown and tapping it opens New habit.
- [x] AC16: Every date cell has an accessible label with the date, progress and level (or scheduled count), and a target at least 48 dp tall spanning its column; month buttons are labelled "Mês anterior" / "Próximo mês"; editable circles have 48×48 dp targets and the Today labels.
- [x] AC17: All new strings exist in pt-BR and en-US with correct plural forms; no emoji; no raw colors in widgets.

## Open questions

None. Resolved on 2026-10-28:

- OQ1: Day details are an inline card below the calendar (as the artboard), today selected by default; not a bottom sheet.
- OQ2: Day details rows have a check circle that toggles within the spec 002 window; tapping the rest of the row opens Habit detail.
- OQ3: A habit counts on a date until the day it was archived; deleted habits never count.
- OQ4: The banner shows the flowered-days count only; the "best month" comparison is left to spec 005.
- OQ5: Months from the earliest habit start date to the current month; no future months.
- OQ6: Four garden levels with four labelled legend entries ("Terra", "Broto", "Folhas", "Flor").
- OQ7: Future dates of the current month are selectable and read-only, listing the scheduled habits.

## Changelog

- 2026-10-28: created; open questions OQ1–OQ7 resolved with the product owner; approved.
- 2026-10-28: `/verify 004`: quality gate green (775 tests), AC1–AC17 proven by automated tests. Status stays In progress until the emulator check (tasks T24) is confirmed.
- 2026-12-09: emulator check (T24) done; the month title now stays on one line at 360 dp. Remaining: final `/verify 004` (T26).
- 2026-12-09: `/verify 004`: format, `flutter analyze` and `flutter test` green (1757 tests, 112 in the spec 004 suites), generated code and ARB parity up to date, AC1–AC17 proven by automated tests plus the T24 emulator check. Status: Done.
