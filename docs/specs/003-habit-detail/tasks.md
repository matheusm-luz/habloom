# 003. Habit detail: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/003-habit-detail`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. This spec has **no data task**: there are no schema changes (`schemaVersion` stays 3, no migration). As in specs 001 and 002, the theme tokens (T9) and the ARB keys (T10) come before presentation, because AGENTS.md rules 9 and 10 forbid string literals and raw colors in widgets; the l10n task near the end (T23) is the en-US and plural check. There are no goldens (plan › Approach); their place is taken by the accessibility tests and the manual emulator check (T24).

## Domain (pure Dart, test first)

- [x] T1. `LocalDate.mondayOfWeek`
  - Do: extend `test/core/time/local_date_test.dart` first: for each weekday of the week of 2026-10-12 (Mon) … 2026-10-18 (Sun), `mondayOfWeek` is 2026-10-12; 2027-01-01 (Fri) → 2026-12-28 (year boundary); 2026-03-01 (Sun) → 2026-02-23 (month boundary). Watch it fail. Add `LocalDate get mondayOfWeek` to `lib/core/time/local_date.dart`.
  - Verify: `flutter test test/core/time/local_date_test.dart` passes.

- [x] T2. `HabitStats` (AC6, AC7)
  - Do: write `test/features/metrics/domain/habit_stats_test.dart` first (table-driven, daily and Mon/Wed/Fri predicates): start = today, unchecked → `completionPercent == null`; start = today, checked → 100; 9 of 10 past days → 90; today unchecked does not lower the rate; today checked raises it; a check-in on a non-scheduled day and one dated tomorrow change nothing; rounding 2/3 → 67, 1/3 → 33, 1/8 → 13; `timesDone` counts only completed dates that are scheduled and ≤ today; `daysSinceStart` is 1 on the start date and 128 after 127 days. Implement `lib/features/metrics/domain/habit_stats.dart` (`HabitStats.compute({startDate, isScheduled, completedDates, today})`).
  - Verify: `flutter test test/features/metrics/domain/habit_stats_test.dart` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|features/" lib/features/metrics/domain` finds nothing.

- [x] T3. `recentWeeksGrid` (AC8)
  - Do: write `test/features/metrics/domain/recent_weeks_grid_test.dart` first (table-driven): 42 cells; `cells[0].date.weekday == 1` and every 7th cell is a Monday; today is in the last row and is the only `isToday` cell; states: done, past scheduled unchecked → missed, today unchecked → pending (never missed), today checked → done, unscheduled weekday / before start / after today → notScheduled (even with a check-in on that date). Cases with today on a Monday and on a Sunday, across a month boundary and a year boundary. Implement `lib/features/metrics/domain/recent_weeks_grid.dart` (`DayCellState`, `DayCell`, `recentWeeksGrid`).
  - Verify: `flutter test test/features/metrics/domain/recent_weeks_grid_test.dart` passes.

- [x] T4. `weeklyDoneSeries` (AC9)
  - Do: write `test/features/metrics/domain/weekly_done_series_test.dart` first (table-driven): 8 weeks, all Mondays, the last one is this week's Monday; `done` counts per week; `complete` true for a full past week, false for a past week with one miss; current week all done up to today → complete; current week with today scheduled and pending → not complete; current week where today is unscheduled and the earlier scheduled days are done → complete; a week split by the start date counts only days from the start; weeks entirely before the start → `beforeStart` and not complete; check-ins on unscheduled days and after today are ignored. Implement `lib/features/metrics/domain/weekly_done_series.dart` (`WeekDone`, `weeklyDoneSeries`).
  - Verify: `flutter test test/features/metrics/domain/` passes.

- [x] T5. `CheckInWindow`: archived habits and `editableDates` (AC11, AC14, domain part)
  - Do: extend `test/features/checkins/domain/check_in_window_test.dart` first: an archived habit → `canEdit` false for today and today − 1; `editableDates` for a daily habit = 8 dates (today − 7 … today); for Mon/Wed/Fri = only those weekdays in the window; with a start date 3 days ago = 4 dates; for an archived habit = empty. Modify `lib/features/checkins/domain/check_in_window.dart`. Existing spec 002 cases keep passing.
  - Verify: `flutter test test/features/checkins/domain/check_in_window_test.dart` passes.

- [x] T6. `HabitDetail` aggregate
  - Do: write `test/features/habits/domain/habit_detail_test.dart` first: `HabitDetail.from(habit, completed, today, editableDates: …)` wires `streak` (same as `StreakCalculator.compute`), `stats`, `grid` and `weeks` from the same inputs and the habit's own `isScheduledOn` / `startDate`; `doneToday` reflects today in the completed set; `editableDates` is passed through; `readOnly` is true only for archived habits. Implement `lib/features/habits/domain/habit_detail.dart` (`habits/domain` imports `streaks/domain` and `metrics/domain`, never `checkins/`).
  - Verify: `flutter test test/features/habits/domain/` passes; `rg "features/checkins" lib/features/habits/domain` finds nothing; `rg "features/habits" lib/features/metrics` finds nothing.

## Data

No task: no schema change, no new DAO or repository method (plan › Data model changes). The detail reads the existing `habits` and `check_ins` streams.

## Application

- [x] T7. `CheckInActions.toggle` rejects archived habits (AC14, actions part)
  - Do: extend `test/features/checkins/application/check_in_actions_test.dart` first: `toggle` on an archived habit for today and for today − 1 throws `CheckInNotEditableException` and the raw `check_ins` table is unchanged. Fix the actions only if the T5 change does not already cover it.
  - Verify: `flutter test test/features/checkins/application/` passes.

- [x] T8. `habitDetailProvider` (AC10, AC12, provider part)
  - Do: extend `test/features/habits/application/habits_providers_test.dart` first (in-memory DB + `FakeClock`): the provider emits a `HabitDetail` for a seeded habit with seeded check-ins; `null` for an unknown id and after the habit is deleted; it emits again after `checkInActions.toggle(habit, today − 3)` with the new streak and `timesDone`; after renaming the habit it emits the new name; crossing midnight emits a detail with the new `today` and shifted `editableDates`; an archived habit gives empty `editableDates`. Add `habitDetailProvider(String id)` to `lib/features/habits/application/habits_providers.dart` (auto-dispose family, previous value kept while refreshing, same pattern as `todayBoardProvider`). Run build_runner.
  - Verify: `flutter test test/features/habits/application/` passes.

## Theme and strings (before presentation)

- [x] T9. Color tokens
  - Do: extend `test/app/theme/app_theme_test.dart` first: `HabloomColors` has `primaryText` (`#1F5C39`) and `barSoft` (`#9CC7AC`); `lerp` / `copyWith` include them; contrast `primaryText` on `primarySoft` ≥ 4.5 and `primary` vs `surfaceMuted` (done vs missed cell) ≥ 3. Implement in `lib/app/theme/app_colors.dart` and `habloom_colors.dart`.
  - Verify: `flutter test test/app/theme/` passes; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart'` finds nothing.

- [x] T10. ARB keys (AC15, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: every new plural key at 1 and 3 in pt and en gives the plan's text (`habitDetailStreakCount`, `habitDetailStreakRecordLine`, `habitDetailRecord`, `habitDetailShieldDays`, `habitDetailShieldResets`, `habitDetailStatDoneLabel`, `habitDetailStatDaysLabel`, `habitDetailBarSemantics`; no "1 dias", "1 vezes", "1 days"); `habitDetailShieldOrdinal` for 2/3/4 in both locales; `dateLong` gives "Quarta, 15 de outubro" / "Wednesday, October 15"; `habitDetailWeekDateFormat` is `dd/MM` / `MM/dd`. Add every key from the plan's l10n table to `lib/l10n/app_pt.arb` (with `@key` descriptions and typed placeholders) and `app_en.arb`; plurals use `=1` / `other`, never `one`. Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Presentation

- [x] T11. `HabitIconTile` size
  - Do: write `test/features/habits/presentation/widgets/habit_icon_tile_test.dart` first: default size is 44×44; `size: 56` gives a 56×56 tile with a 28 dp icon. Add the optional `size` to `lib/features/habits/presentation/widgets/habit_icon_tile.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/habit_icon_tile_test.dart test/features/habits/presentation/habit_icon_visuals_test.dart` passes.

- [x] T12. `DetailStreakCard` (AC3)
  - Do: write `test/features/habits/presentation/widgets/detail_streak_card_test.dart` first: (35, 41) → "35 dias", "seguidos · recorde: 41 dias", `FlameIcon` found; (1, 1) → "1 dia", "seguidos · recorde: 1 dia"; (0, 5) → "Comece hoje sua sequência", "Recorde: 5 dias", no `FlameIcon`; (0, 0) → no "Recorde" text; merged semantics label "Sequência: 35 dias seguidos. Recorde: 41 dias.". Implement `widgets/detail_streak_card.dart` (`alertBackground` / `alertText`, `AppRadius.lg`, 64 dp flame).
  - Verify: `flutter test test/features/habits/presentation/widgets/detail_streak_card_test.dart` passes.

- [x] T13. `ShieldCard` (AC4)
  - Do: write `test/features/habits/presentation/widgets/shield_card_test.dart` first (table): streaks 1, 20, 21, 65, 66 → title "Escudo nível 1/1/2/2/3 ativo", body "até 1 dia / 1 dia / 2 dias / 2 dias / 3 dias" (bold span) and "No 2º/2º/3º/3º/4º dia"; the matching tile has the "nível atual" semantics and the 2 dp `primary` border, the others do not; streak 0 → "Escudo inativo", "Faça seu primeiro check-in para ativar o escudo.", `LucideIcons.shield`, no tile marked current; tile texts "1–20 dias · zera com 2 faltas", "21–65 dias · zera com 3 faltas", "66+ dias", "Hábito formado", "zera com 4 faltas". Implement `widgets/shield_card.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/shield_card_test.dart` passes.

- [x] T14. `StatTiles` (AC6, AC7, display part)
  - Do: write `test/features/habits/presentation/widgets/stat_tiles_test.dart` first: (92, 118, 128) → "92%" / "conclusão", "118" / "vezes feito", "128" / "dias desde o início"; `completionPercent == null` → "—"; (1 time, 1 day) → "vez feito", "dia desde o início"; the three tiles share the width equally. Implement `widgets/stat_tiles.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/stat_tiles_test.dart` passes.

- [x] T15. `RecentWeeksGridCard` (AC8, AC11, AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/recent_weeks_grid_card_test.dart` first, feeding a hand-built `List<DayCell>` and `editableDates`: title "Últimas 6 semanas", header "S T Q Q S S D", 42 cells, legend "Cumprido" / "Não cumprido" / "Não programado"; each cell's label is date + state ("Quarta, 15 de outubro: cumprido"); only cells in `editableDates` are buttons, with hint "Toque para marcar" (pending/missed) or "Toque para desmarcar" (done); tapping an editable cell calls `onToggle(date)` once, tapping a non-editable one does nothing; today's cell has the 2 dp `textPrimary` outline; at 412 dp width each editable target is ≥ 48×48 and adjacent targets touch (no gaps); at 360 dp targets are 48 dp tall and there is no overflow. Implement `widgets/recent_weeks_grid_card.dart` (full-column targets, inset visual square, theme tokens only).
  - Verify: `flutter test test/features/habits/presentation/widgets/recent_weeks_grid_card_test.dart` passes.

- [x] T16. `WeeklyDoneChartCard` (AC9, AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/weekly_done_chart_card_test.dart` first, feeding a hand-built `List<WeekDone>`: title "Dias cumpridos por semana", 8 columns, value text above each bar, label "13/10" under the bar for the week of 2026-10-13; bar height = done / 7 of the track (`tester.getSize`); complete bars use `primary`, others `barSoft`; a `beforeStart` week has an empty bar and no value; one semantics node per column: "Semana de 13/10: 5 dias cumpridos", "Semana de 13/10: 1 dia cumprido", "Semana de 13/10: antes do início". Implement `widgets/weekly_done_chart_card.dart` (plain widgets, no fl_chart).
  - Verify: `flutter test test/features/habits/presentation/widgets/weekly_done_chart_card_test.dart` passes.

- [x] T17. Route and `HabitDetailScreen` shell (AC2 stale route part, AC13 back button)
  - Do: add `test/helpers/habit_detail.dart` (`openDetail(tester, name)`). Write `test/features/habits/presentation/habit_detail_screen_test.dart` first: navigating to `AppRoutes.habitDetail(id)` shows the 56 dp icon tile, the name, the schedule summary ("Todos os dias" / "Seg, Qua, Sex"), a back button labelled "Voltar" and "Editar"; no spinner before the first value; a route for an unknown id lands on Today with no "popped the last page" assertion. Extend the router / `app_test.dart`: `/today/habits/new` still opens New habit. Add `AppRoutes.habitDetail` and the `habits/:habitId` route (root navigator, `MaterialPage`, `edit` as its child) to `lib/app/router.dart`; implement `habit_detail_screen.dart` with the top bar, header and the leave-on-`null` logic (`_leaving` flag).
  - Verify: `flutter test test/features/habits/presentation/habit_detail_screen_test.dart test/app/` passes.

- [x] T18. Navigation from Today and back from Edit (AC1, AC2)
  - Do: extend `today_screen_test.dart` first: tapping the "Ler" card name opens `HabitDetailScreen` for it; tapping the circle checks it and `find.byType(HabitDetailScreen)` finds nothing; rows in "Outros dias" and "Arquivados" open the detail. Extend `habit_detail_screen_test.dart`: Editar → rename "Ler" to "Ler mais" → Salvar → back on the detail showing "Ler mais"; archive from Edit → on Today with "Hábito arquivado" and "Desfazer"; delete (confirm) → on Today once, the habit gone, no double-pop assertion. Extend `habit_form_screen_test.dart`: delete returns `HabitFormResult.deleted`; change the `openCard` helper to "open detail, then tap Editar". Implement `HabitFormResult.deleted`, `_openEdit` in the detail (pop with `archived` / `deleted`), and `_openDetail` in `today_screen.dart` for the card and both sections' rows.
  - Verify: `flutter test test/features/habits/presentation/` passes (all spec 001/002 tests included).

- [x] T19. Detail body and past-day toggle (AC3–AC5, AC10, AC11, screen part)
  - Do: extend `habit_detail_screen_test.dart` first: the body shows streak card → at-risk notice (only when at risk) → shield card → stat tiles → grid card → chart card in that order; a daily habit with check-ins on today − 3 and today − 2 and none yesterday shows the same `AtRiskNotice` text as on Today, and tapping today's cell removes it (AC5); tap the cell for today − 3 (scheduled, unchecked) → a live check-in for that date, the streak card, "vezes feito", the cell state and that week's bar value change after `pump`, one `lightImpact` recorded; tap again → the row has `deleted_at` set; then back on Today the card's streak label shows the new value (AC10); cells for today − 8, tomorrow, before the start and an unscheduled weekday write nothing when tapped (AC11). Wire `habitDetailProvider` into the screen and implement `_toggle(date)` (haptic + `checkInActions.toggle`, catching `CheckInNotEditableException`).
  - Verify: `flutter test test/features/habits/presentation/habit_detail_screen_test.dart` passes.

- [x] T20. Midnight rollover on the detail (AC12)
  - Do: extend `habit_detail_screen_test.dart` first: `FakeClock` at 2026-10-15 23:59 on the detail of a daily habit with today checked → advance 2 min and `tester.pump(const Duration(minutes: 2))` → today's outline is on 2026-10-16 (pending); the 2026-10-08 cell is no longer a button and 2026-10-16 is; the streak card counts 2026-10-15 as a past done day; a tap on a cell that became non-editable between render and tap is swallowed (no exception, no write). Fix wiring if the test exposes gaps.
  - Verify: `flutter test test/features/habits/presentation/habit_detail_screen_test.dart` passes.

- [x] T21. Archived habit detail (AC14, screen part)
  - Do: extend `habit_detail_screen_test.dart` first: an archived habit opened from "Arquivados" shows "Arquivado" under the name, no grid cell has button semantics, tapping any cell writes nothing, and the streak, shield, stats, grid and chart still show its history. Fix wiring if the test exposes gaps.
  - Verify: `flutter test test/features/habits/presentation/habit_detail_screen_test.dart` passes.

- [x] T22. Accessibility guidelines (AC13)
  - Do: write `test/features/habits/presentation/habit_detail_accessibility_test.dart` first, at 412 dp width: `matchesSemantics` for one cell of each state ("Quarta, 15 de outubro: cumprido", "… não cumprido", "… pendente", "… não programado"); editable cells `isButton` with the right hint; each editable cell's hit area ≥ 48×48; each bar announces its summary or the before-start label; the shield's current tile announces "nível atual"; the back button is labelled "Voltar"; the screen passes `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline` and `textContrastGuideline`; the flame is not in the semantics tree. Add a 360 dp case: no overflow, cell targets 48 dp tall. Fix widgets if any check fails.
  - Verify: `flutter test test/features/habits/presentation/habit_detail_accessibility_test.dart` passes.

## l10n

- [x] T23. en-US copy and plurals (AC15)
  - Do: add an en-US smoke test to `habit_detail_screen_test.dart` with device locale `en_US`: "Back", "Edit", "Shield level 1 active", "in a row · best: 1 day", "completion", "Last 6 weeks", "Days done per week", a week label "10/13", a cell label "Wednesday, October 15: done" and the hint "Tap to mark". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/core/widgets` finds no string literals.

## Manual check (in place of goldens / integration)

- [x] T24. Emulator check
  - Do: on an Android emulator (`flutter run`), at 360 dp and 412 dp widths: open a habit from Today, "Outros dias" and "Arquivados"; layout against the **Hábito** artboard (with the spec's listed differences); toggle a past day in the grid, light haptic, everything updates at once with no visible lag, and Today reflects it; Editar → save → back on the detail; archive and delete return to Today; missed vs not-scheduled cells are distinguishable (if not, add the dashed border from plan.md › Risks); TalkBack reads cells, bars, the streak card and "Voltar"; no emoji anywhere.
  - Verify: findings noted in the PR description, and any fixes made with tests.

## Docs and final

- [x] T25. Docs
  - Do: `docs/architecture/overview.md`: drop `habit_detail/` from the folder sketch, say the detail lives in `habits/`, and note the `habits/domain` → `metrics/domain` direction. `docs/architecture/data-model.md`: editable dates add "not archived"; the "Derived" table points to `habit_stats.dart`, `recent_weeks_grid.dart` and `weekly_done_series.dart`. `docs/design/design-system.md`: `primaryText` and `barSoft`. `docs/specs/README.md`: spec 003 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T26. Final: run `/verify 003`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and paste the output. Walk through AC1–AC15 against the tests above and the T24 emulator check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 003` report with real command outputs; every AC ticked.
