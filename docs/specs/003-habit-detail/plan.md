# 003. Habit detail: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

A new Habit detail screen, built on the spec 002 values. It adds no tables and no stored derived values ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)). One provider, `habitDetailProvider(id)`, combines the habit stream, the completed dates and `todayProvider` into a pure `HabitDetail`. A tap on a grid cell calls the existing `CheckInActions.toggle(habit, date)`. Drift emits, and everything on the screen (and on Today) is recomputed.

Key decisions:

- **The screen lives in `habits/presentation/`, not in a new `habit_detail/` feature.** The overview's folder sketch lists `habit_detail/`, but the screen needs `HabitIconTile`, `AtRiskNotice`, `scheduleSummary` and the weekday names. All of these are in `habits/presentation/`, and AGENTS.md rule 4 forbids importing another feature's `presentation/`. Moving them to `core/` would not work either: `HabitIconTile` and `scheduleSummary` need `habits/domain` types, and `core/` must not import feature code. Today already lives in `habits/` for the same reason. `overview.md` is updated to drop `habit_detail/` and say the detail belongs to `habits/`. No ADR is needed because no rule changes.
- **The per-habit metrics go in `metrics/domain/`**, where `data-model.md` already puts "completion rates, weekly series, 6-week grid", so spec 005 can reuse them. Like `StreakCalculator`, they take `startDate`, an `isScheduled` predicate, a `Set<LocalDate>` of completed dates and `today`, and import no feature code. `habits/domain` imports `metrics/domain`, never the other way. Spec 005's cross-habit code has to keep this direction: it should take per-habit inputs, or live in `metrics/application`.
- **`HabitDetail` (in `habits/domain`) is the screen's aggregate**, the same pattern as `TodayBoard`. It gets the editable dates as a plain `Set<LocalDate>`, so `habits/domain` does not import `checkins/domain`. That keeps the no-cycle rule from the spec 002 plan. The set comes from a new `CheckInWindow.editableDates(habit, today)`, which the provider calls.
- **Archived = read-only, enforced in the domain.** `CheckInWindow.canEdit` also returns false when `habit.isArchived`. The grid shows no editable cell, and `CheckInActions.toggle` rejects the write even if a stale widget calls it (AC14). Nothing in spec 002 changes: Today never toggles archived habits.
- **Routes.** The detail is `/today/habits/:habitId` on the root navigator. The artboard has no bottom bar, and the route matches Edit habit. Edit stays at `/today/habits/:habitId/edit`, now nested under the detail route. `habits/new` stays declared before `habits/:habitId`, so "new" is never taken as an id.
- **Returning to Today after archive or delete.** `HabitFormResult` gains `deleted`. When the detail gets `archived` or `deleted` back from Edit, it pops itself with that result. Today awaits the detail push the same way it awaited the Edit push before, so "Hábito arquivado" with "Desfazer" still shows on Today. If `habitDetailProvider` emits `null` (deleted, or a stale route), the detail also leaves: `pop` when it can, else `go(AppRoutes.today)`. A `_leaving` flag stops a double pop when the result and the `null` emission arrive together.
- **The chart is plain widgets, not fl_chart.** It is 8 fixed bars with a value and a label, and each bar needs its own semantics node. A `Row` of `FractionallySizedBox` bars does that with no new dependency, and it is simpler to test than fl_chart semantics. fl_chart arrives with spec 005's line charts.
- **Midnight.** The provider watches `todayProvider`, which re-emits at local midnight. A tap reads the clock at tap time (`CheckInActions.toggle`). If a cell became non-editable between the render and the tap, the screen catches `CheckInNotEditableException` and does nothing. The rebuilt grid already shows the new window.
- **No goldens**, for the same cross-OS reason as spec 002. Visual checks use widget finders and decoration/semantics assertions.

### Spec points to confirm

1. **Current-week highlight with today pending.** The spec says the current week is highlighted "when all its scheduled days up to today are done and at least one is done". This plan counts today as one of those days, so if today is scheduled and unchecked, the bar is not highlighted until the user checks in. The single rule for every week is: `scheduled > 0 && done == scheduled`, counting scheduled days on or after the start date and on or before today. Past weeks satisfy "at least one done" automatically.
2. **Semantics for an empty (pre-start) bar.** The spec gives no copy. The plan adds "Semana de 13/10: antes do início" / "Week of 10/13: before start".
3. **Week label in en-US.** "dd/MM" reads wrong in en-US, so the pattern itself is an l10n key: pt-BR `dd/MM`, en-US `MM/dd`.
4. **48×48 dp cells do not fit 7 across on common phones.** 7 × 48 = 336 dp with no gaps. On a 360 dp phone, the card's inner width is 360 − 2·16 (screen) − 2·16 (card) = 296 dp, so each column gets about 42 dp. On a 412 dp phone it is 348 dp, which fits. Two options:
   - **(a)** The targets are the full column width × 48 dp tall, touching each other with no gaps, and the visual square is inset. That makes them ≥ 48 dp on 412 dp phones and about 42 dp wide on 360 dp phones. AC13 would need to say "48 dp tall, full column width".
   - **(b)** The grid card bleeds to the screen edges on narrow screens, which breaks the column layout of the screen.

   This plan assumes **(a)**.

## Data model changes

None. `schemaVersion` stays 3, so there is no migration. The detail reads the existing `habits` stream (`watchById`) and the `check_ins` stream (`watchAll`). `data-model.md`:
- the editable-dates line adds "not archived";
- the "Derived" table lists the files that compute completion rate, the 6-week grid and the weekly series.

## Files

| Layer | File | Change |
|---|---|---|
| metrics / domain | `lib/features/metrics/domain/habit_stats.dart` | new: `HabitStats {int? completionPercent, int timesDone, int daysSinceStart}` and `HabitStats.compute({startDate, isScheduled, completedDates, today})`. Counted days = scheduled days in [start, yesterday], plus today when completed. Percent = `(done * 100 / counted).round()`, or `null` when counted is 0. Times done = completed dates that are scheduled and ≤ today. Days since start = `startDate.daysUntil(today) + 1` |
| metrics / domain | `lib/features/metrics/domain/recent_weeks_grid.dart` | new: `enum DayCellState {done, missed, pending, notScheduled}`, `DayCell {date, state, isToday}`, `recentWeeksGrid({startDate, isScheduled, completedDates, today, weeks = 6})` → `List<DayCell>` of 42, starting on the Monday 5 weeks before this week's Monday |
| metrics / domain | `lib/features/metrics/domain/weekly_done_series.dart` | new: `WeekDone {monday, done, scheduled, beforeStart}` + `complete` getter (`!beforeStart && scheduled > 0 && done == scheduled`), and `weeklyDoneSeries({…, today, weeks = 8})`. Only days ≤ today count in the current week |
| core / time | `lib/core/time/local_date.dart` | modify: `LocalDate get mondayOfWeek` (shared by the grid and the series) |
| checkins / domain | `lib/features/checkins/domain/check_in_window.dart` | modify: `canEdit` is false for archived habits; new `static Set<LocalDate> editableDates({required Habit habit, required LocalDate today})` (the dates in today − 7 … today for which `canEdit` is true) |
| habits / domain | `lib/features/habits/domain/habit_detail.dart` | new: `HabitDetail {habit, today, doneToday, streak: StreakStatus, stats: HabitStats, grid: List<DayCell>, weeks: List<WeekDone>, editableDates: Set<LocalDate>}`; `factory from(Habit, Set<LocalDate> completed, LocalDate today, {required Set<LocalDate> editableDates})`; `bool get readOnly => habit.isArchived` |
| habits / application | `lib/features/habits/application/habits_providers.dart` | modify: add `habitDetailProvider(String id)` |
| habits / presentation | `lib/features/habits/presentation/habit_detail_screen.dart` | new: `HabitDetailScreen(habitId)`. A `ConsumerStatefulWidget` that renders nothing until the first value (no spinner), leaves on `null`, and shows top bar → header → streak card → `AtRiskNotice` (when `streak.atRisk`) → shield card → stat tiles → grid card → chart card in one `ListView`. It owns `_openEdit` and `_toggle(date)` (haptic + `toggle`, catching `CheckInNotEditableException`) |
| habits / presentation | `lib/features/habits/presentation/widgets/detail_streak_card.dart` | new: `alertBackground` card, radius `AppRadius.lg`, 64 dp `FlameIcon` + "N dias" / "seguidos · recorde: M dias" in `alertText`; streak 0 → "Comece hoje sua sequência" (+ "Recorde: M dias" when best > 0), no flame; one merged semantics label |
| habits / presentation | `lib/features/habits/presentation/widgets/shield_card.dart` | new: `LucideIcons.shieldCheck` (`shield` when inactive), title, body with the "T dia(s)" part bold, and 3 level tiles (`surfaceMuted`; current one `primarySoft` with a 2 dp `primary` border and `primaryText` text, plus the "nível atual" semantics) |
| habits / presentation | `lib/features/habits/presentation/widgets/stat_tiles.dart` | new: 3 tiles in a `Row` of `Expanded` (value in the display font + label) |
| habits / presentation | `lib/features/habits/presentation/widgets/recent_weeks_grid_card.dart` | new: title, weekday header (`weekdayLetter`), a 7-column grid of cells, and the 3-entry legend. Each cell is a `Semantics` node (label = date + state). Editable cells are `button`s with a hint and a 48×48 hit area via `InkResponse`; the grid grows in height to fit. The visual cell is square inside the hit area |
| habits / presentation | `lib/features/habits/presentation/widgets/weekly_done_chart_card.dart` | new: title, 8 columns with value text, bar (`FractionallySizedBox(heightFactor: done / 7)`) and "dd/MM" label. One merged `Semantics` per column; empty bar and no value when `beforeStart` |
| habits / presentation | `lib/features/habits/presentation/widgets/habit_icon_tile.dart` | modify: optional `size` (default 44; 56 in the header, icon scales to half) |
| habits / presentation | `lib/features/habits/presentation/habit_form_screen.dart` | modify: `HabitFormResult.deleted`, returned by `_delete` |
| habits / presentation | `lib/features/habits/presentation/today_screen.dart` | modify: `_openEdit` → `_openDetail` (push `habitDetail`, show the archived notice on `HabitFormResult.archived`). Used by the card and by both sections' rows |
| app | `lib/app/router.dart` | modify: `AppRoutes.habitDetail(id)`; `habits/:habitId` route (root navigator, `MaterialPage`), with `edit` as its child |
| theme | `lib/app/theme/app_colors.dart`, `habloom_colors.dart` | new tokens (below) |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys (below); `lib/l10n/gen/*` regenerated |
| docs | `docs/architecture/overview.md`, `data-model.md`, `docs/design/design-system.md` | modify: folder list (no `habit_detail/`), editable dates rule, derived-values locations, new tokens |

### New color tokens

From the Hábito artboard. Contrast was computed for each pair (WCAG).

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `primaryText` | `#1F5C39` | text in the highlighted shield tile | 6.75 on `primarySoft` (`primary` is only 4.29) |
| `barSoft` | `#9CC7AC` | chart bars that are not complete | decorative: the value is printed above each bar and announced |

Existing tokens are reused for everything else:
- streak card: `alertBackground` / `alertText` (6.89);
- level tiles: `surfaceMuted` with `textSecondary` (4.62; the canvas's `#F4F0E8` is not needed);
- done cell / complete bar: `primary`;
- missed cell: `surfaceMuted` (the canvas `#EDE6D9` is a near twin);
- not scheduled cell: `surface` with a 1 dp `outlineStrong` border;
- pending cell: `surface`;
- today outline: 2 dp `textPrimary`.

Done vs missed is 4.06:1.

## Providers and state

| Provider | Type | Exposes |
|---|---|---|
| `habitDetailProvider(String id)` | `Future<HabitDetail?>` family, auto-dispose (same pattern as `todayBoardProvider`: previous value kept while refreshing) | `null` when `habitProvider(id)` is `null`; otherwise `HabitDetail.from(habit, (await completedDatesProvider.future)[id] ?? {}, today, editableDates: CheckInWindow.editableDates(habit: habit, today: today))` with `today = await todayProvider.future` |

The screen reuses `checkInActionsProvider.toggle(habit, date)` (spec 002). `habitProvider`, `completedDatesProvider` and `todayProvider` are unchanged.

Presentation state: only `_leaving` in `HabitDetailScreen`. There is no optimistic cell state, as on Today.

## l10n keys

Each key has an `@key` description in `app_pt.arb`. Plurals use `=1` / `other`, never `one` (spec 002 note). Keys whose count can be 0 (`habitDetailBarSemantics`, `habitDetailStatDoneLabel`) also have `=0`: gen-l10n turns `=1` into Intl's `one:` argument, and the pt CLDR `one` category also matches 0, so without `=0` a count of 0 would read "1 dia cumprido". Reused: `habitStreakNone`, `habitStreakDays`, `habitAtRiskLastChance`, `habitAtRiskProtect`, `habitArchivedSnackbar`, `scheduleEveryDay` / `weekdayShort` (via `scheduleSummary`), `weekdayLong`, `weekdayLetter`.

| Key | pt-BR | en-US |
|---|---|---|
| `habitDetailBack` | Voltar | Back |
| `habitDetailEdit` | Editar | Edit |
| `habitDetailArchived` | Arquivado | Archived |
| `habitDetailStreakCount(count)` plural | =1: 1 dia · other: {count} dias | =1: 1 day · other: {count} days |
| `habitDetailStreakRecordLine(best)` plural | =1: seguidos · recorde: 1 dia · other: seguidos · recorde: {best} dias | =1: in a row · best: 1 day · other: in a row · best: {best} days |
| `habitDetailRecord(best)` plural | =1: Recorde: 1 dia · other: Recorde: {best} dias | =1: Best: 1 day · other: Best: {best} days |
| `habitDetailStreakSemantics(streak, record)` (Strings: `habitStreakDays`, `habitDetailRecord`) | Sequência: {streak}. {record}. | Streak: {streak}. {record}. |
| `habitDetailShieldActive(level)` | Escudo nível {level} ativo | Shield level {level} active |
| `habitDetailShieldInactive` | Escudo inativo | Shield inactive |
| `habitDetailShieldDays(count)` plural | =1: 1 dia · other: {count} dias | =1: 1 day · other: {count} days |
| `habitDetailShieldOrdinal(size)` select | 2{2º} 3{3º} 4{4º} other{{size}º} | 2{2nd} 3{3rd} 4{4th} other{{size}th} |
| `habitDetailShieldBody(days, ordinal)` | Você pode ficar até {days} sem cumprir. No {ordinal} dia seguido sem, a chama some e a contagem volta a zero. | You can go up to {days} without doing it. On the {ordinal} missed day in a row, the flame goes out and the count goes back to zero. |
| `habitDetailShieldInactiveBody` | Faça seu primeiro check-in para ativar o escudo. | Check in for the first time to turn on the shield. |
| `habitDetailShieldRange1` / `2` / `3` | 1–20 dias · 21–65 dias · 66+ dias | 1–20 days · 21–65 days · 66+ days |
| `habitDetailShieldFormed` | Hábito formado | Habit formed |
| `habitDetailShieldResets(misses)` plural | =1: zera com 1 falta · other: zera com {misses} faltas | =1: resets after 1 miss · other: resets after {misses} misses |
| `habitDetailShieldCurrent` | nível atual | current level |
| `habitDetailStatPercent(percent)` | {percent}% | {percent}% |
| `habitDetailStatEmpty` | — | — |
| `habitDetailStatRateLabel` | conclusão | completion |
| `habitDetailStatDoneLabel(count)` plural | =1: vez feito · other: vezes feito | =1: time done · other: times done |
| `habitDetailStatDaysLabel(count)` plural | =1: dia desde o início · other: dias desde o início | =1: day since start · other: days since start |
| `habitDetailGridTitle` | Últimas 6 semanas | Last 6 weeks |
| `habitDetailLegendDone` / `Missed` / `NotScheduled` | Cumprido · Não cumprido · Não programado | Done · Missed · Not scheduled |
| `habitDetailCellState(state)` select | done{cumprido} missed{não cumprido} pending{pendente} notScheduled{não programado} | done{done} missed{missed} pending{pending} notScheduled{not scheduled} |
| `dateLong(weekday, day, month)` | {weekday}, {day} de {month} | {weekday}, {month} {day} |
| `habitDetailCellLabel(date, state)` | {date}: {state} | {date}: {state} |
| `habitDetailCellMarkHint` / `UnmarkHint` | Toque para marcar · Toque para desmarcar | Tap to mark · Tap to unmark |
| `habitDetailChartTitle` | Dias cumpridos por semana | Days done per week |
| `habitDetailWeekDateFormat` | dd/MM | MM/dd |
| `habitDetailBarSemantics(date, count)` plural on `count` | =1: Semana de {date}: 1 dia cumprido · other: Semana de {date}: {count} dias cumpridos | =1: Week of {date}: 1 day done · other: Week of {date}: {count} days done |
| `habitDetailBarBeforeStart(date)` | Semana de {date}: antes do início | Week of {date}: before start |

Month names in `dateLong` come from `DateFormat.MMMM(locale)`, as in the Today header. `todayHeaderDate` is left as it is.

## New dependencies

None. `intl` (`DateFormat`) and `HapticFeedback` are already available, and the chart is plain widgets (see Approach).

## Test plan

Helpers reused: `seedHabit`, `seedCheckIns`, `streak_cases.dart`, `FakeClock`, `pumpHabloomApp`, `pumpLocalized`, `reveal` / `revealAndTap`, `haptics.dart`. New: `openDetail(tester, name)` in `test/helpers/habit_detail.dart` (taps the card body, settles). The spec 001/002 `openCard` helper in `habit_form_screen_test.dart` becomes "open detail, then tap Editar".

| AC | Test type | Test file / what it checks |
|---|---|---|
| AC1 | widget | `today_screen_test.dart`: tap the card name → `HabitDetailScreen` for that habit; tap the circle → checked, no route pushed (`find.byType(HabitDetailScreen)` finds nothing). "Outros dias" and "Arquivados" rows open the detail too |
| AC2 | widget | `habit_detail_screen_test.dart`: Editar → rename "Ler" to "Ler mais" → Salvar → back on the detail showing "Ler mais". Archive from there → on Today with "Hábito arquivado"; delete (confirm) → on Today, the habit is gone. A stale route for a deleted id → Today |
| AC3 | widget | `detail_streak_card_test.dart`: (35, 41) → "35 dias", "seguidos · recorde: 41 dias", flame found; (1, 1) → "1 dia", "seguidos · recorde: 1 dia"; (0, 5) → "Comece hoje sua sequência", "Recorde: 5 dias", no `FlameIcon`; (0, 0) → no "Recorde" text. Semantics label "Sequência: 35 dias seguidos. Recorde: 41 dias." |
| AC4 | widget (table) | `shield_card_test.dart`: streaks 1, 20, 21, 65, 66 → title level 1/1/2/2/3, body "até 1 dia / 1 dia / 2 dias / 2 dias / 3 dias" and "No 2º/2º/3º/3º/4º dia"; the matching tile has the "nível atual" semantics and the `primary` border; streak 0 → "Escudo inativo", the inactive body, no tile marked current |
| AC5 | widget | `habit_detail_screen_test.dart`: seed `d d` and miss yesterday → the same `AtRiskNotice` text as on Today; tap today's cell → the notice is gone |
| AC6 | unit (table) | `test/features/metrics/domain/habit_stats_test.dart`: start = today → `null`; start = today and today checked → 100; 9 of 10 past days → 90; today unchecked does not lower the rate; today checked raises it; a check-in on a non-scheduled day and one dated tomorrow change nothing; rounding 2/3 → 67 and 1/3 → 33, plus a .5 case (1/8 → 13) |
| AC7 | unit | same file: times done counts only scheduled, ≤ today, completed dates; days since start = 1 on the start date and 128 after 127 days; a Mon/Wed/Fri schedule |
| AC8 | unit (table) | `recent_weeks_grid_test.dart`: 42 cells; `cells[0].date.weekday == 1` and every 7th cell is a Monday; today is in the last row and the only `isToday`; states for done / past missed / today unchecked (pending, never missed) / unscheduled weekday / before start / after today. Cases with today on a Monday and on a Sunday, and across a month and a year boundary |
| AC9 | unit (table) | `weekly_done_series_test.dart`: 8 weeks, all Mondays, the last one is this week's Monday; done counts; `complete` for a full past week, a past week with one miss, the current week all done up to today, the current week with today pending (not complete, see spec point 1), and a week split by the start date (only days from the start count); weeks entirely before the start → `beforeStart` |
| AC10 | widget + application | `habit_detail_screen_test.dart`: tap the cell for today − 3 (scheduled, unchecked) → a live check-in for that date exists; the streak card, "vezes feito", the cell state and that week's bar value change after `pump`; one light haptic is recorded; tap again → the row is soft-deleted (`deleted_at` set). Then back on Today, the card's streak label shows the new value. `habits_providers_test.dart`: `habitDetailProvider` emits again after `toggle` |
| AC11 | unit + widget | `check_in_window_test.dart`: `editableDates` for a daily habit = 8 dates; for Mon/Wed/Fri = only those weekdays; with a start date 3 days ago = 4 dates. Widget: cells for today − 8, tomorrow, before the start and an unscheduled weekday have no button semantics, and tapping them writes nothing |
| AC12 | widget | `FakeClock` at 2026-10-15 23:59 on the detail of a daily habit with today checked → advance 2 min + `pump` → the `isToday` outline is on 2026-10-16 (pending); the 2026-10-08 cell is no longer editable and 2026-10-16 is; the streak counts 2026-10-15 as a past done day. `habits_providers_test.dart`: the provider re-emits with the new `today` |
| AC13 | widget | `habit_detail_accessibility_test.dart`: `matchesSemantics` for one cell of each state ("Quarta, 15 de outubro: cumprido"), the editable ones `isButton` with the hint "Toque para desmarcar" / "Toque para marcar", each editable cell's hit area ≥ 48×48 (`tester.getSize`) and `meetsGuideline(androidTapTargetGuideline)` + `labeledTapTargetGuideline`; each bar has "Semana de 13/10: 5 dias cumpridos" or the before-start label; the back button is labelled "Voltar" |
| AC14 | unit + widget | `check_in_window_test.dart`: an archived habit → `canEdit` false, `editableDates` empty. `check_in_actions_test.dart`: `toggle` on an archived habit throws and writes nothing. Widget: an archived habit's detail (opened from "Arquivados") shows "Arquivado", and no cell has button semantics |
| AC15 | unit + widget | `check_arb_parity_test.dart` covers the new keys; `app_localization_test.dart` formats each new plural key at 1 and 3 in pt and en (no "1 dias", "1 vezes"); an en-US smoke test of the detail ("Edit", "Last 6 weeks", "Days done per week", "Shield level 1 active", week label "10/13"); `app_colors` stays the only file with hex literals (existing check) |

Supporting tests:
- `local_date_test.dart`: `mondayOfWeek` for each weekday and across a year boundary.
- `habit_detail_test.dart`: `HabitDetail.from` wires the streak, stats, grid and series from the same inputs; `doneToday`; `readOnly` for archived habits.
- `router` / `app_test.dart`: `/today/habits/new` still opens New habit (not a detail for id "new").
- `habit_form_screen_test.dart`: delete returns `HabitFormResult.deleted`; the existing archive notice test passes through the detail.

## Risks and mitigations

- **Spec 001/002 tests that open Edit by tapping the card** (`openCard` and others in `habit_form_screen_test.dart` and `today_screen_test.dart`) will now land on the detail. Mitigation: update the helpers in the same task as the navigation change, then run the full suite.
- **Double navigation on delete.** The form returns `deleted` and the stream emits `null` around the same frame. Mitigation: the `_leaving` flag, plus a widget test that deletes from the detail and asserts Today is shown once, with no "popped the last page" assertion.
- **Low contrast between missed and not-scheduled cells** (`surfaceMuted` vs an outlined `surface`, about 1.2:1 fill to fill). The state is also in each cell's label and in the legend, and missed vs done (the distinction that matters) is 4.06:1. If it reads poorly on a device during `/verify`, give not-scheduled cells a dashed border; that needs no new token.
- **48×48 targets in a 7-column grid** (spec point 4). The plan's choice: each column is a full-width target with no gaps (the visual square sits inset inside it), and the column is 48 dp wide whenever the screen allows. A widget test at 360 dp checks for no overflow, and the AC13 test runs at 412 dp.
- **The `habits/domain` → `metrics/domain` direction** limits spec 005. Mitigation: it is written down in this plan and in `overview.md`; spec 005 decides whether cross-habit metrics take per-habit inputs.
- **Recompute cost** per emission: the streak walk plus 42 + 56 days per open detail. This is negligible next to Today's board.

## Implementation notes

Where the code differs from the tables above (2026-10-27):

- `HabitIconTile`'s static `size` constant is now `defaultSize` (44), because the new optional `size` field takes the name; the icon is `size / 2`.
- `HabitDetail` has no value equality: `TodayBoard` has none either, and list/set equality would need `package:collection` as a direct dependency.
- The date helpers `longDate` (via `dateLong`) and `weekLabel` (via `habitDetailWeekDateFormat`) sit with the weekday helpers in `habits/presentation/habit_icon_visuals.dart`, shared by the grid and the chart.
- The per-item widgets are public so tests can find them: `ShieldLevelTile`, `StatTile`, `RecentWeeksGridCell`, `WeeklyDoneBar`.
- Leaving on a `null` emission only happens while the detail is the current route. When the habit is deleted from Edit, the stream can emit `null` while Edit is still on top; the detail then waits for Edit's `deleted` result instead of popping Edit by mistake.
- Grid cells: the visual square is inset 3 dp inside each full-width, 48 dp tall target. The 8-week chart track is 96 dp for 7 days.
