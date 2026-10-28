# 003. Habit detail

- **Status:** Done
- **Roadmap:** Phase 1, row 003 ([roadmap](../../product/roadmap.md)); features [F1. Daily habits](../../product/features.md#f1-daily-habits) (past-day editing), [F2. Streak](../../product/features.md#f2-streak), [F3. Shield rule](../../product/features.md#f3-shield-rule), [F4. Metrics](../../product/features.md#f4-metrics) (per-habit part)
- **Related ADRs:** [0004](../../adr/0004-feature-first-architecture.md), [0006](../../adr/0006-local-date-checkins-and-derived-streaks.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Today shows one line per habit: is it done, how long is the streak, is it at risk. Users who care about a habit want more: their record, how strong the shield is and what it forgives, how consistent they have been over the last weeks, and a way to fix a day they forgot to mark. This spec adds the Habit detail screen, which turns the values computed in spec 002 (best streak, shield level, misses left) into something the user can see, and adds the UI for editing past days within the window defined in spec 002.

## User stories

- As a user, I want to open a habit and see its current streak and my record so that I know what I am protecting.
- As a user, I want to see my shield level and how many misses it forgives so that a bad day does not make me give up.
- As a user, I want to see the last weeks of a habit at a glance so that I can spot my gaps.
- As a user, I want to see how many days I completed per week so that I can tell whether I am improving.
- As a user, I want to mark or unmark a recent past day I forgot so that my streak reflects what I actually did.
- As a user, I want to reach the edit form from the habit's page.

## Scope

**In:**
- Habit detail screen for one habit, opened from Today.
- Header: icon, name, schedule summary, back and "Editar" actions.
- Streak card: current streak and best streak.
- At-risk notice (same rule and copy as Today, spec 002).
- Shield card: current shield level, what it tolerates, and the three levels with the current one highlighted.
- Stat tiles: completion rate, times done, days since start.
- "Últimas 6 semanas" grid.
- "Dias cumpridos por semana" bar chart.
- Past-day editing within the spec 002 window (today + previous 7 days, scheduled days only).

**Out:**
- Reminder time in the subtitle (spec 006).
- Overall metrics, cross-habit charts and insights (spec 005).
- Agenda / garden (spec 004).
- Header streak pill on Today (revisit with spec 005).
- Changes to the streak engine or the editing window: both are defined in spec 002 and reused as they are.
- Notes or comments on check-ins; quantity / timer habits (Phase 2).

## Rules and behaviour

Terms follow the [glossary](../../product/glossary.md). Streak, best streak, shield, at-risk and misses left are the spec 002 values, derived from check-ins ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)).

### Navigation

- Tapping a habit card in "Seus hábitos" on Today opens its detail (until now it opened Edit habit). The check circle keeps toggling today's check-in.
- From the detail, "Editar" opens Edit habit for that habit. Saving returns to the detail, updated.
- Archiving or deleting from Edit habit opened via the detail returns to Today (with the "Hábito arquivado" notice for archive, as in spec 001).
- Back returns to the previous screen.
- If the app stays open across midnight, the detail updates to the new day (today's cell, editable window, streak).
- Rows in "Outros dias" and "Arquivados" also open the detail (instead of Edit habit).

### Streak card

- Shows the current streak and the best streak.
- Streak 0: no flame; shows "Comece hoje sua sequência" and, when best streak > 0, the record.

### Shield

| Shield level | Streak | Shield size | Misses tolerated |
|---|---|---|---|
| none | 0 | none | none |
| `sprouting` | 1–20 | 2 | 1 |
| `growing` | 21–65 | 3 | 2 |
| `formed` | 66+ | 4 | 3 |

- The card names the current level as a number (level 1 = `sprouting`, 2 = `growing`, 3 = `formed`), states how many consecutive misses are tolerated and on which miss the streak resets, and shows the three levels with the current one highlighted.
- Streak 0: the card says the shield is inactive and that the first check-in activates it; no level is highlighted.

### Stat tiles

- **Completion rate**: completed scheduled days / scheduled days, from the start date through yesterday, plus today when it is checked. Today unchecked is not counted. Rounded to a whole percent. With no counted day, shows "—".
- **Times done**: number of completed scheduled days (live check-ins on scheduled days, up to today).
- **Days since start**: calendar days from the start date to today, inclusive (1 on the day the habit is created).
- Check-ins on non-scheduled dates and after today are ignored, as in the streak engine.

### Last 6 weeks grid

- 6 rows × 7 columns, Monday first (S T Q Q S S D), one row per calendar week; the last row is the current week.
- Each cell is a date and has one state:
  - **done**: scheduled day with a check-in;
  - **missed**: past scheduled day without a check-in;
  - **pending**: today, scheduled, without a check-in (never shown as missed);
  - **not scheduled**: not on the schedule, before the start date, or in the future.
- Today's cell has an outline.

### Done days per week chart

- 8 bars, one per calendar week (Monday–Sunday), the last bar is the current week.
- Each bar's value is the number of done scheduled days in that week; its height is relative to 7.
- A bar is highlighted when all of that week's scheduled days are done (current week: when all its scheduled days up to and including today are done and at least one is done; so today, if scheduled and unchecked, keeps the bar from being highlighted).
- Weeks entirely before the start date show an empty bar with no value.
- Label under each bar: the week's Monday as "dd/MM" (en-US: "MM/dd").

### Past-day editing

- Editing happens in the "Últimas 6 semanas" grid: tapping an editable cell toggles that date directly (no confirmation). Cells outside the window are not interactive.
- Editable dates follow spec 002: today and today − 1 … today − 7, scheduled days on or after the start date. Other dates cannot be changed.
- Changing a past day uses the same toggle rule as Today (create / soft-delete / restore; one live check-in per date) and gives a light haptic.
- After a change, the streak, best streak, shield, at-risk notice, stats, grid and chart update at once, and Today reflects it.

### Archived habits

- Archived habits keep their history; the detail of an archived habit is read-only (no past-day editing) and shows "Arquivado" under the name.

## UX

Design canvas: [Habloom](https://claude.ai/code/artifact/faa0ab3b-44d5-4976-a6bc-3e4805f1ab79), artboard **Hábito** (`Habito`). Differences from the artboard: no reminder in the subtitle (spec 006); "o emoji some" becomes "a chama some" (no emoji in the UI); the chart labels use dates instead of "S1…S8"; the grid has a third legend entry for not-scheduled days.

Screen, top to bottom (scrolls as one column):

1. **Top bar:** back button (accessible label "Voltar") and "Editar" button.
2. **Header:** icon tile (icon color + tint), name (title style), subtitle with the schedule summary ("Todos os dias" or e.g. "Seg, Qua, Sex"); "Arquivado" when archived.
3. **Streak card** (warm flame style):
   - streak ≥ 1: flame + "N dias" ("1 dia"), below "seguidos · recorde: M dias" ("… recorde: 1 dia");
   - streak 0: "Comece hoje sua sequência"; when best > 0, "Recorde: M dias" below.
   - Screen readers: "Sequência: N dias seguidos. Recorde: M dias."
4. **At-risk notice** (only while at risk): same copy as Today (spec 002), both variants.
5. **Shield card** (shield icon):
   - Title: "Escudo nível 1 ativo" / "Escudo nível 2 ativo" / "Escudo nível 3 ativo"; streak 0: "Escudo inativo".
   - Body, active: "Você pode ficar até **T dia(s)** sem cumprir. No Sº dia seguido sem, a chama some e a contagem volta a zero." (T = tolerated, S = shield size).
   - Body, inactive: "Faça seu primeiro check-in para ativar o escudo."
   - Three tiles: "1–20 dias · zera com 2 faltas", "21–65 dias · zera com 3 faltas", "66+ dias · Hábito formado · zera com 4 faltas"; the current one highlighted (and announced as "nível atual").
6. **Stat tiles** (3 across): "92%" / "conclusão", "118" / "vezes feito", "128" / "dias desde o início".
7. **"Últimas 6 semanas"** card: weekday header "S T Q Q S S D", the grid, legend "Cumprido", "Não cumprido", "Não programado". Each cell has an accessible label with the full date and state, e.g. "Quarta, 15 de outubro: cumprido". Editable cells are buttons whose targets are 48 dp tall and span the full column width, with no gaps between targets (the visual square is inset). That gives 48 dp or more on screens 412 dp or wider, and about 42 dp on a 360 dp screen, where 7 × 48 dp does not fit. They add "Toque para marcar" / "Toque para desmarcar".
8. **"Dias cumpridos por semana"** card: 8 bars with the value above and "dd/MM" below. Screen readers get one summary per bar, e.g. "Semana de 13/10: 5 dias cumpridos"; a week before the start date reads "Semana de 13/10: antes do início".

States:
- **New habit (created today):** streak 0 card, inactive shield, rate "—" (or "100%" once checked today), "1" day since start, grid and chart mostly not scheduled.
- **Habit not found / deleted** (e.g. opened from a stale route): returns to Today.
- **Loading:** no spinner for a local read; content appears when ready.

All touch targets ≥ 48×48 dp; stroke icons only (flame is the existing filled accent); no emoji; colors from theme tokens.

## Acceptance criteria

- [x] AC1: Given a habit in "Seus hábitos", when the user taps the card (not the circle), then its detail opens; tapping the circle still toggles today's check-in without opening it.
- [x] AC2: Given the detail, when the user taps "Editar", changes the name and saves, then the detail shows the new name; archiving or deleting from there returns to Today.
- [x] AC3: Given a habit with streak 35 and best 41, then the streak card shows "35 dias" and "seguidos · recorde: 41 dias"; with streak 1 and best 1, "1 dia" and "… recorde: 1 dia"; with streak 0 and best 5, "Comece hoje sua sequência" and "Recorde: 5 dias" with no flame; with streak 0 and best 0, no record line.
- [x] AC4: Given streaks 1, 20, 21, 65 and 66, then the shield card shows the matching level, tolerated misses (1/1/2/2/3) and reset miss (2/2/3/3/4), with the matching tile highlighted; given streak 0, "Escudo inativo" and no tile highlighted.
- [x] AC5: Given a habit at risk, then the detail shows the same at-risk notice as its Today card; after checking in today, it disappears.
- [x] AC6 (domain, table-tested): completion rate counts scheduled days from the start date through yesterday plus today only when checked; ignores non-scheduled and future check-ins; shows "—" when no day is counted; rounds to a whole percent.
- [x] AC7 (domain): times done counts live check-ins on scheduled days up to today; days since start is inclusive (1 on the start date).
- [x] AC8 (domain): the 6-week grid has 42 dates, Monday-first rows, the last row containing today, and each cell in the right state (done, missed, pending, not scheduled), with today unchecked as pending, never missed.
- [x] AC9 (domain): the weekly chart has 8 Monday-start weeks ending with the current week, each with the count of done scheduled days, "complete" flags as defined, and weeks before the start date marked empty.
- [x] AC10: Given a scheduled date within the last 7 days without a check-in, when the user marks it from the detail, then a check-in exists for that date and the streak, stats, grid and chart update at once; unmarking soft-deletes it; Today reflects the change.
- [x] AC11: Dates outside the window (older than 7 days, future, before the start date, not scheduled) cannot be changed from the detail.
- [x] AC12: Given the app open on the detail at 23:59, when the clock passes midnight, then today's cell, the editable window and the streak follow the new date.
- [x] AC13: Every grid cell and chart bar has an accessible label with date and state/value; editable cells are buttons with targets 48 dp tall spanning the full column width (48×48 dp or more on screens 412 dp or wider); the back button is labelled "Voltar".
- [x] AC14: Given an archived habit's detail, then "Arquivado" is shown and no date can be changed.
- [x] AC15: All new strings exist in pt-BR and en-US with correct plural forms; no emoji; no raw colors in widgets.

## Open questions

None. Resolved on 2026-10-27:

- OQ1: Past days are edited by tapping an editable cell of the "Últimas 6 semanas" grid; it toggles directly, no confirmation.
- OQ2: Rows in "Outros dias" and "Arquivados" also open the detail; archived habits are read-only.
- OQ3: Tiles are completion rate since the start date, "vezes feito" and "dias desde o início".
- OQ4: Shield levels are numbered 1/2/3 ("Escudo nível N ativo"); the level 3 tile adds "Hábito formado".

## Changelog

- 2026-10-27: created; open questions OQ1–OQ4 resolved with the product owner; approved.
- 2026-10-27: changes from the plan review: today pending keeps the current week's bar from being highlighted; the week label is "MM/dd" in en-US; a screen-reader label for weeks before the start date; grid cell targets are 48 dp tall and span the full column width, because 7 × 48 dp does not fit on 360 dp screens (UX item 7 and AC13 reworded).
- 2026-10-27: `/verify 003`: quality gate green (622 tests), AC1–AC15 proven by automated tests. Status stays In progress until the emulator check (tasks T24) is confirmed.
- 2026-10-28: emulator check (T24) confirmed by the product owner on a device. Status: Done.
