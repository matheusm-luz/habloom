# 005. Metrics: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/005-metrics`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. This spec has **no data task**: there are no schema changes (`schemaVersion` stays 3, no migration). There are no new theme tokens (plan › Files), so there is no theme task. As in specs 001–004, the ARB keys (T9) come before presentation, because AGENTS.md rule 9 forbids string literals in widgets; the l10n task near the end (T23) is the en-US and plural check. There are no goldens (plan › Approach); their place is taken by the accessibility tests and the manual emulator check (T24).

Default test clock (plan › Test plan): 2026-10-15 09:00 (Thursday). Semana = 9–15 Oct; Mês = 7 Sep … 18 Oct; Ano = Nov 2025 … Oct 2026.

## Domain (pure Dart, test first)

- [x] T1. `completionPercent` and `CompletionTally` (AC2, rounding part)
  - Do: write `test/features/metrics/domain/completion_tally_test.dart` first (table): `completionPercent` (0,0) → `null`; (0,3) → 0; (3,3) → 100; (1,8) → 13; (1,3) → 33; (2,3) → 67; (5,8) → 63; (1,200) → 1; (1,201) → 0. `CompletionTally`: `zero` is (0,0); `+` adds both fields; `percent` uses `completionPercent`; `==` / `hashCode`. Implement `lib/features/metrics/domain/completion_tally.dart` (integer half up: `(200 * done + counted) ~/ (2 * counted)`, no doubles).
  - Verify: `flutter test test/features/metrics/domain/completion_tally_test.dart` passes.

- [x] T2. `DateRange`
  - Do: write `test/features/metrics/domain/date_range_test.dart` first: `DateRange(first, last)` with `first > last` throws (assert); `dates` of 2026-09-29 … 2026-10-02 crosses the month end in order; a one-day range has one date; `contains` is true on `first` and `last` and false on the day before and after; `==` / `hashCode`. Implement `lib/features/metrics/domain/date_range.dart`.
  - Verify: `flutter test test/features/metrics/domain/date_range_test.dart` passes.

- [x] T3. `TrackedHabit` and the habit-day rule (AC1, domain part)
  - Do: add `test/helpers/metrics.dart` with `trackedDaily(...)` / `trackedOn(...)` builders for `TrackedHabit`. Write `test/features/metrics/domain/tracked_habit_test.dart` first (table, today 2026-10-15) for `tallyOn` with (countsOn, date vs today, checked) → (done, counted): past counting checked (1,1); past counting unchecked (0,1); today checked (1,1); today unchecked (0,0); tomorrow checked (0,0); not counting but checked (0,0); not counting unchecked (0,0). `tallyIn(DateRange, today)` sums `tallyOn` over the range, including a range that ends after today. Implement `lib/features/metrics/domain/tracked_habit.dart`.
  - Verify: `flutter test test/features/metrics/domain/tracked_habit_test.dart` passes.

- [x] T4. `MetricsPeriod` buckets (AC3, period part)
  - Do: write `test/features/metrics/domain/metrics_period_test.dart` first: week on 2026-10-15 → 7 one-day ranges 9 … 15 Oct (oldest first), previous → 2 … 8 Oct; month on a Thursday (2026-10-15), a Monday (2026-10-12) and a Sunday (2026-10-18) → 6 Monday–Sunday ranges, the last contains today, the first starts on 2026-09-07 (and on 2026-09-07 for the Monday and Sunday cases too), previous → the 6 weeks before with no gap or overlap; year on 2026-10-15 → 12 month ranges Nov 2025 … Oct 2026, the last is the whole of October (`YearMonth.firstDay` … `lastDay`), previous → Nov 2024 … Oct 2025; year on 2027-01-10 → Feb 2026 … Jan 2027 (crosses the year); `spanOf` gives first-of-first … last-of-last. Implement `lib/features/metrics/domain/metrics_period.dart` (`MetricsPeriod`, `bucketsOf`, `previousBucketsOf`, `spanOf`), reusing `YearMonth` and `LocalDate.mondayOfWeek`.
  - Verify: `flutter test test/features/metrics/domain/metrics_period_test.dart` passes.

- [x] T5. `MetricsSummary` (AC2 pooled, AC3 gaps, AC4)
  - Do: write `test/features/metrics/domain/metrics_summary_test.dart` first: `points` has one `MetricsPoint` per bucket of the period, in order; pooled rate ≠ average of points (bucket A 1/1, bucket B 1/4 → `percent == 40`, not 63) (AC2); a bucket before the first habit's start date and a day with no scheduled habit have `percent == null` (AC3); trend from rounded percents: 80 vs 74 → 6; 70 vs 73 → −3; equal → 0; previous empty → `null`; current empty → `null`; `checkIns == tally.done`, including today's check-ins and excluding check-ins on days the habit does not count (AC4); `byHabit[id]` is each habit's tally over the period; `hasData` is false when the period has no counted habit-day. Implement `lib/features/metrics/domain/metrics_summary.dart` (`MetricsPoint`, `MetricsSummary.compute`).
  - Verify: `flutter test test/features/metrics/domain/metrics_summary_test.dart` passes.

- [x] T6. `findWeekdayInsight` (AC6)
  - Do: write `test/features/metrics/domain/weekday_insight_test.dart` first (table, today 2026-10-15): `InsightThresholds` are 8 weeks / 3 days / 50%; the window is `today − 56 … today − 1` (a miss today is ignored; a miss 57 days ago is ignored); every weekday appears 8 times for a daily habit started long ago; 2 counted Fridays (habit started 2 weeks ago) never qualify; 3 counted with 1 missed (33%) does not qualify, with 2 missed (67%) does; exactly 50% (4 of 8) qualifies; highest miss rate wins; tie on rate → more misses; then the earlier habit in the input order; then the earlier weekday (Monday first); none qualifying → `null`; the result carries `habitId`, `weekday`, `counted`, `missed`. Implement `lib/features/metrics/domain/weekday_insight.dart` (rates compared by cross-multiplying, no doubles).
  - Verify: `flutter test test/features/metrics/domain/weekday_insight_test.dart` passes.

- [x] T7. `MetricsBoard` aggregate (AC1, AC5, AC6 board part)
  - Do: write `test/features/habits/domain/metrics_board_test.dart` first (today 2026-10-15): a habit with check-ins before its start date, on an unscheduled weekday and on/after its archive date changes neither `summary.checkIns` nor any rate (AC1); rows use the selected period (a habit at 100% on `week` and 50% on `month`); order 92, 86, 71, 71, `null` with the two 71s in user order (AC5); archived and deleted habits are absent from `rows` but archived ones are in `summary` (their days before the archive date); a habit created today and unchecked → `percent == null`; each row's `streak` equals the `TodayBoard` streak for the same inputs; `hasHabits` false with no habits and true with only archived ones; the insight only considers active habits (an archived habit with the worst Friday is skipped) and maps back to its `Habit` and weekday (AC6). Implement `lib/features/habits/domain/metrics_board.dart` (`MetricsHabitRow`, `MetricsInsight`, `MetricsBoard.from`; stable sort by index).
  - Verify: `flutter test test/features/habits/domain/metrics_board_test.dart test/features/metrics/domain/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|/data/|/application/|/presentation/|features/habits" lib/features/metrics/domain` finds nothing.

## Data

No task: no schema change, no new DAO or repository method (plan › Data model changes). Metrics reads the existing `habitsProvider` and `completedDatesProvider`.

## Application

- [x] T8. `MetricsPeriodController` and `metricsBoardProvider` (AC8, AC12, provider part)
  - Do: write `test/features/metrics/application/metrics_providers_test.dart` first (in-memory DB + `FakeClock` at 2026-10-15 09:00): the initial period is `week`; `select(month)` changes it and survives every listener being removed (keep-alive); `metricsBoardProvider` emits a board for seeded habits and check-ins, emits again with a new `checkIns` after `checkInActions.toggle(habit, today − 1)`, emits again with `month` after `select(month)`, and after crossing midnight emits with the new `today` while the period stays selected. Implement `lib/features/metrics/application/metrics_providers.dart` (keep-alive notifier; auto-dispose `Future` provider keeping the previous value while refreshing, as `agendaPageProvider`). Run build_runner.
  - Verify: `dart run build_runner build -d` exits 0; `flutter test test/features/metrics/application/` passes.

## Strings (before presentation)

- [x] T9. ARB keys (AC14, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: `metricsCheckInsSemantics` and `metricsHabitStreak` at 0, 1 and 3, and `metricsTrendChange` up/down at 1 and 3 and flat, in pt and en, give the plan's text (no "1 pontos", "1 dias", "1 days"); `metricsPeriodTab`, `metricsPeriodName`, `metricsTrendLabel`, `metricsTrendComparedTo` for the three periods; `monthShort` m1 … m12 ("Mai" / "May", "Out" / "Oct"); `metricsInsightWeekday` for all seven days ("às sextas", "aos sábados" / "on Fridays"); `metricsInsightBody` with a name gives "“Treinar 30 minutos” é o hábito que mais escapa às sextas.". Add every key from the plan's l10n table to `lib/l10n/app_pt.arb` (with `@key` descriptions and typed placeholders) and `app_en.arb`; plurals use `=0` (where the count can be 0) / `=1` / `other`. If gen-l10n rejects the nested select + plural in `metricsTrendChange`, split it as the plan says and update the plan. Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Presentation

- [x] T10. `StatTile` `emphasized` and `semanticsLabel`
  - Do: extend `test/features/habits/presentation/widgets/stat_tiles_test.dart` first: `emphasized: true` → `primary` fill, no border, value and label in `onPrimary`; `semanticsLabel` set → it replaces the merged text as the only label; defaults unchanged (existing Habit detail tile cases keep passing). Implement in `widgets/stat_tiles.dart`.
  - Verify: `flutter test test/features/habits/presentation/` passes (Habit detail unchanged).

- [x] T11. `monthShortName` and `metricsPointLabel`
  - Do: extend `test/features/habits/presentation/habit_icon_visuals_test.dart` first: `monthShortName(l10n, 5)` → "Mai" / "May", `10` → "Out" / "Oct"; `metricsPointLabel` for `week` and the 9 Oct bucket → "Sex" / "Fri"; for `month` and the 7–13 Sep bucket → "07/09" / "09/07"; for `year` and the October bucket → "Out" / "Oct". Add both to `habit_icon_visuals.dart`.
  - Verify: `flutter test test/features/habits/presentation/habit_icon_visuals_test.dart` passes.

- [x] T12. `ChartGeometry` and `MetricsChartPainter`
  - Do: write `test/features/habits/presentation/widgets/metrics_chart_painter_test.dart` first: `ChartGeometry.of([20, 60, null, 80], Size(300, 150))` → two segments (2 points, 1 point); x evenly spaced across the width with 8 dp padding on each side; y of 0% on the baseline, 50% and 100% on the guide-line `y`s; `last` is the 80% point; all `null` → no segments and `last == null`; a single non-null value → one one-point segment. `shouldRepaint` is true when the percents or colors change and false otherwise. Implement `widgets/metrics_chart_painter.dart` (geometry + painter as in the plan's Files table).
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_chart_painter_test.dart` passes.

- [x] T13. `MetricsHeader` and `MetricsPeriodSelector` (AC7, AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/metrics_header_test.dart` first: "Seu progresso" above "Métricas", the title is a semantics header. Write `metrics_period_selector_test.dart` first: three segments "Semana", "Mês", "Ano"; each ≥ 48 dp tall and the three share the width; the selected one has the `surface` fill and `textPrimary` text, the others `textSecondary`; tapping "Mês" calls `onSelected(MetricsPeriod.month)` once; semantics: the group has role `tabBar` and label "Período", each segment role `tab`, `isButton`, and only the selected one `isSelected`. Implement `widgets/metrics_header.dart` and `widgets/metrics_period_selector.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_header_test.dart test/features/habits/presentation/widgets/metrics_period_selector_test.dart` passes.

- [x] T14. `MetricsSummaryTiles` (AC4, AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/metrics_summary_tiles_test.dart` first, feeding hand-built values: (92, +6, 22, `week`) → "92%" / "média geral" on the emphasised tile, "+6" / "pts vs. semana passada", "22" / "check-ins"; −3 → "−3"; 0 → "0"; `month` / `year` → "pts vs. mês anterior" / "pts vs. ano anterior"; 1 check-in → "check-in"; empty → "—", "—", "0"; semantics "Média geral: 92%", "Variação: mais 6 pontos em relação à semana passada", "Variação: menos 1 ponto …", "Variação: sem variação …", "22 check-ins", and empty "Média geral: —", "Variação: sem dados", "0 check-ins". Implement `widgets/metrics_summary_tiles.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_summary_tiles_test.dart` passes.

- [x] T15. `MetricsChartCard` (AC3, AC11, AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/metrics_chart_card_test.dart` first, feeding hand-built points: title "Desempenho geral", caption "% de hábitos cumpridos"; 7 week labels "Sex … Qui"; one `MetricsLineChart` 150 dp tall whose semantics label is "Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, …" with its children excluded; no data → the painter has no segments and "Seus dados aparecem aqui depois do primeiro dia." shows; 12 year labels at 360 dp → no overflow. Implement `widgets/metrics_chart_card.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_chart_card_test.dart` passes.

- [x] T16. `MetricsHabitListCard` and `MetricsHabitRowTile` (AC5, AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/metrics_habit_list_card_test.dart` first, feeding hand-built rows: title "Por hábito"; rows in the given order; a row shows the name, `FlameIcon` and "35" when streak ≥ 1 and no flame at 0, "92%" and a bar with `widthFactor == 0.92` in the habit's accent foreground; `null` → "—" and `widthFactor == 0`; a long name ellipsizes without overflow at 360 dp; each row ≥ 48 dp tall, `isButton`, label "Ler 10 páginas: 92% de conclusão, sequência de 35 dias. Abrir detalhes." (and "sem dados de conclusão, sem sequência" for an empty row); tapping calls `onOpen(habit)`; no rows → "Nenhum hábito ativo.". Implement `widgets/metrics_habit_list_card.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_habit_list_card_test.dart` passes.

- [x] T17. `MetricsInsightCard` (AC10, widget part)
  - Do: write `test/features/habits/presentation/widgets/metrics_insight_card_test.dart` first: for "Treinar 30 minutos" and weekday 5 → title "Ponto de atenção", body "“Treinar 30 minutos” é o hábito que mais escapa às sextas.", suggestion "Que tal planejar esse dia com mais carinho?"; weekdays 6 and 7 → "aos sábados" / "aos domingos"; `alertBackground` fill, `AppRadius.lg`, text and `LucideIcons.circleAlert` in `alertText`; the icon is excluded from semantics and the card reads as one node. Implement `widgets/metrics_insight_card.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/metrics_insight_card_test.dart` passes.

- [x] T18. Routes under the Metrics branch and the screen shell (AC7, AC11)
  - Do: add `openMetrics(tester)` and `findHabitRow(String name)` to `test/helpers/metrics.dart`. Extend `test/app/app_test.dart` first: `/metrics/habits/new` opens New habit (not a detail for id "new"); `/metrics/habits/:id` opens Habit detail; `/today/...` and `/agenda/...` routes unchanged. Write `test/features/habits/presentation/metrics_screen_test.dart` first: open Metrics → header, "Semana" selected, tiles, 7 chart labels "Sex … Qui" and rows match seeded data (AC7); no habits → "Nenhum hábito ainda", the body and "Criar hábito", no selector, tiles or chart; tap → `HabitFormScreen` at `/metrics/habits/new`; save → back on Metrics with the selector (AC11); one habit created today, unchecked → tiles "—", "—", "0", the chart's no-data message, the row with "—" and an empty bar; only archived habits → "Nenhum hábito ativo." and tiles computed from their past days (AC11); no spinner before the first value. Update `home_shell_test.dart` (and any test using the placeholder) for the new screen. Implement `AppRoutes.metricsNewHabit` / `metricsHabitDetail` and the Metrics branch with `routes: _habitRoutes()` in `lib/app/router.dart`; implement `habits/presentation/metrics_screen.dart` wired to `metricsPeriodControllerProvider` / `metricsBoardProvider`; delete `lib/features/metrics/presentation/metrics_screen.dart`.
  - Verify: `flutter test test/app/ test/features/habits/presentation/` passes (all spec 001–004 tests included).

- [x] T19. Switching periods on the screen (AC7)
  - Do: extend `metrics_screen_test.dart` first: tap "Mês" → labels "07/09 … 12/10", "pts vs. mês anterior", the average tile, check-ins and a row's percent change to the month values; tap "Ano" → 12 labels "Nov … Out", "pts vs. ano anterior", values change; back to "Semana" → the week values again. Fix wiring if the tests expose gaps.
  - Verify: `flutter test test/features/habits/presentation/metrics_screen_test.dart` passes.

- [x] T20. Updates from other tabs and the insight on screen (AC8, AC10)
  - Do: extend `metrics_screen_test.dart` first: with Metrics opened once, check a habit on Today → back on Metrics: "check-ins" +1, the average tile and that row change; from Today open Habit detail and edit yesterday → the chart's yesterday point changes (asserted through the `MetricsLineChart` semantics label); in the Agenda toggle a past Friday so a pair crosses 50% → the insight card appears on Metrics (AC8). Seed "Treinar 30 minutos" daily with 6 of the last 8 Fridays missed → the card reads "“Treinar 30 minutos” é o hábito que mais escapa às sextas. Que tal planejar esse dia com mais carinho?"; with no qualifying pair → no `MetricsInsightCard` (AC10). Fix wiring if the tests expose gaps.
  - Verify: `flutter test test/features/habits/presentation/metrics_screen_test.dart` passes.

- [x] T21. Habit detail from Metrics, back and archive (AC9)
  - Do: extend `metrics_screen_test.dart` first: select "Mês", tap a row → `HabitDetailScreen` for that habit at `/metrics/habits/:id`; back → Metrics with "Mês" still selected; Editar from that detail lands on `/metrics/habits/:id/edit` and back returns to the detail; archive from Edit → back on Metrics with "Hábito arquivado" and "Desfazer", the row is gone; "Desfazer" brings it back. Implement `_openDetail(habit)` in `metrics_screen.dart` (push `metricsHabitDetail`, archived snackbar on the result).
  - Verify: `flutter test test/features/habits/presentation/` passes.

- [x] T22. Midnight rollover and accessibility (AC12, AC13)
  - Do: extend `metrics_screen_test.dart` first: `FakeClock` at 2026-10-15 23:59 on "Semana" with an unchecked habit → advance 2 min + `pump`: labels "Sáb … Sex", 15 Oct now counts as missed and lowers the average, 16 Oct's unchecked habit is not counted; on "Mês" at 2026-10-18 23:59 (Sunday) → after midnight the first label is "14/09" and the period stays "Mês" (AC12). Write `test/features/habits/presentation/metrics_accessibility_test.dart` at 412 dp: tab bar labelled "Período", three `SemanticsRole.tab` nodes, the selected one `isSelected`, each ≥ 48 dp tall; tiles "Média geral: 92%", "Variação: mais 6 pontos em relação à semana passada", "22 check-ins"; chart "Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, …"; a row "Ler 10 páginas: 92% de conclusão, sequência de 35 dias. Abrir detalhes." (`isButton`, height ≥ 48); `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline` and `textContrastGuideline`; at 360 dp on "Ano" no overflow (AC13). Fix widgets if any check fails (fallback for the tab roles in plan › Risks).
  - Verify: `flutter test test/features/habits/presentation/metrics_screen_test.dart test/features/habits/presentation/metrics_accessibility_test.dart` passes.

## l10n

- [x] T23. en-US copy and plurals (AC14)
  - Do: add an en-US smoke test to `metrics_screen_test.dart` with device locale `en_US`: "Your progress", "Metrics", "Week" / "Month" / "Year", "overall average", "pts vs. last week", "Overall performance", "% of habits done", labels "Fri … Thu", "By habit", the insight "“Treinar 30 minutos” is the habit you miss most on Fridays." and "How about planning that day with extra care?". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/core/widgets` finds no string literals; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart'` finds nothing.

## Manual check (in place of goldens / integration)

- [x] T24. Emulator check (waived: not run; spec marked Done at the product owner's request on 2026-10-28)
  - Do: on an Android emulator (`flutter run`), at 360 dp and 412 dp widths: layout against the **Métricas** artboard (with the spec's listed differences); switch Semana / Mês / Ano and check the labels fit; check a habit on Today and see Metrics update; open a detail from a row and come back to the same tab; the line, gaps, area, dots and emphasised last point read clearly; the insight card reads as attention without being alarming; TalkBack announces the tabs as tabs with the selected one, the tiles, the chart summary and the rows; no emoji anywhere.
  - Verify: findings noted in the PR description, and any fixes made with tests.

## Docs and final

- [x] T25. Docs
  - Do: `docs/architecture/overview.md`: rule 8 (Metrics screen in `habits/presentation`, logic in `metrics/domain` + `habits/domain/metrics_board.dart` + `metrics/application`; detail routes under the three branches) and the folder sketch (`metrics/` = domain + application). `docs/architecture/data-model.md`: "Derived" table ("Cross-habit rates, insights" → `features/metrics/domain/{completion_tally,metrics_period,metrics_summary,weekday_insight}.dart`; new row "Metrics tab aggregate" → `features/habits/domain/metrics_board.dart`). `docs/design/design-system.md`: chart and insight token use. `docs/specs/README.md`: spec 005 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T26. Final: run `/verify 005`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and paste the output. Walk through AC1–AC14 against the tests above and the T24 emulator check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 005` report with real command outputs; every AC ticked.
