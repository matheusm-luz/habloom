# 005. Metrics: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

The Metrics tab replaces the placeholder. It adds no tables and stores no derived values ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)). Everything is computed from the habits stream, the completed dates, `todayProvider` and the selected period, the same inputs the Agenda uses.

Key decisions:

- **Same split as specs 003 and 004.** The screen reuses `TodayEmptyState`, `StatTile`, `weekdayShortName`, `weekLabel` and `HabitAccentColors`, which live in `habits/presentation/` (or need `habits/domain` types). AGENTS.md rule 4 keeps other features from importing them. So:
  - `metrics/domain`: the cross-habit math. Pure Dart and, per `overview.md` rule 8, it takes **per-habit inputs** (`TrackedHabit`: id, a `countsOn` predicate, completed dates), never `Habit`, because `habits/domain` already imports `metrics/domain`.
  - `habits/domain/metrics_board.dart`: the aggregate the screen shows, built from `Habit`s, like `HabitDetail` and `TodayBoard`. It maps each `Habit` to a `TrackedHabit`, calls `metrics/domain`, adds streaks (`StreakCalculator`) and pairs results back with their `Habit`.
  - `metrics/application`: the selected-period notifier and `metricsBoardProvider`.
  - `habits/presentation/metrics_screen.dart` + `widgets/metrics_*`: the screen. `lib/features/metrics/presentation/` (the placeholder) is deleted.
  - No rule changes, so no ADR. See "Spec points to confirm", point 1.
- **"Counts on a date" is reused, not redefined.** A habit-day counts when `Habit.countsOn(date)` (spec 004) and `date <= today`; on today it counts only when done (spec 003 rule, as `HabitStats`). Check-ins on dates where the habit does not count are never read.
- **Integer rounding.** `completionPercent(done, counted) = (200 * done + counted) ~/ (2 * counted)`, `null` when `counted == 0`. Exact half up with no floating point (12.5% → 13%). `HabitStats` is not changed.
- **Pooled tallies.** Each bucket is a `CompletionTally(done, counted)`. The period rate is the sum of its buckets' tallies, never an average of points.
- **Periods as date ranges.** A `DateRange(first, last)` value in `metrics/domain`. Semana = 7 one-day buckets `today − 6 … today`. Mês = 6 Monday–Sunday buckets from `today.mondayOfWeek − 35` (the current week's future days simply do not count). Ano = 12 month buckets from `YearMonth.of(today).plusMonths(−11)` (reuses `YearMonth` from spec 004). The previous period is the same bucket list shifted back one period length.
- **Trend from the shown numbers.** `trend = percent − previousPercent` using the rounded whole percents, so the tile always matches the "Média geral" it sits next to; `null` when either is `null`.
- **The chart is a `CustomPainter`, not fl_chart.** fl_chart is in the stack table but not in `pubspec.yaml` yet. The chart is small (two guide lines, a line with gaps, area fill, dots) and needs a single semantics summary, which a painter inside one `Semantics` node gives directly. The geometry (points → x/y, split into segments at gaps) is a pure, unit-tested function; the painter only draws it. Same reasoning as spec 003's bar chart.
- **Period state is keep-alive.** `MetricsPeriodController` is `keepAlive: true` and starts at `week`, so the tab survives going to Habit detail and back, and switching tabs, but not a restart (spec).
- **Routes under the Metrics branch.** The `_habitRoutes()` helper from spec 004 is also mounted under `/metrics`. `AppRoutes.metricsHabitDetail(id)` and `AppRoutes.metricsNewHabit` are added. Habit detail already opens Edit under its own `matchedLocation`, so nothing else changes.
- **Tabs announced as tabs.** Flutter 3.47 has `SemanticsRole.tabBar` / `SemanticsRole.tab`. The selector is a custom segmented row (the artboard's look) wrapped in `Semantics(role: tabBar)`, each segment `Semantics(role: tab, selected: …, button: true)`. Material `TabBar` is not used: it needs a `TabController` that would have to be kept in sync with the notifier.
- **No goldens**, for the same cross-OS reason as specs 002–004. Looks are checked with finders and decoration/semantics assertions.

### Spec points to confirm

1. **Screen location.** Metrics is the third tab screen in `habits/presentation/` (Today, Agenda, Metrics, plus Habit detail and the form). Spec 004's plan named spec 005 as the moment to decide whether an ADR should instead let other features import a small public set of habit widgets. This plan **keeps the current rule** (no ADR): it is the smallest change and stays consistent. If you prefer the ADR now, it would be ADR 0008 and would move the Agenda and Metrics screens back to their own `presentation/` folders in a separate refactor spec, not here.
2. **"Today order".** Today shows two sections ("Seus hábitos", then "Outros dias"), so "Today order" could mean section order. The plan reads it as **the user's habit order** (`sortOrder`, the single order every list uses within its section). This does not depend on which habits are scheduled today, so ties do not reshuffle from one day to the next.
3. **"Last 8 calendar weeks before today".** The plan uses the **56 days `today − 56 … today − 1`**, so every weekday appears exactly 8 times. Monday–Sunday calendar weeks would give the current week's weekdays one extra or one fewer occurrence than the others.
4. **Habit started inside the insight window.** Days before `startDate` do not count (`countsOn`), so a habit created 2 weeks ago has at most 2 counted Fridays and cannot qualify (minimum 3). This is what the spec's rule gives; it is listed so it is not mistaken for a bug.
5. **Archived habits in the tiles and chart.** Following the spec, archived habits' days before their archive date are in "Média geral", the trend, check-ins and the chart, but not in "Por hábito" or the insight. A habit archived inside the period therefore moves the overall rate without a row explaining it.
6. **Archiving from a detail opened in Metrics.** As on Today and the Agenda, `HabitFormResult.archived` shows the "Hábito arquivado" snackbar with "Desfazer". The spec does not say; the plan does this for consistency.
7. **Small-tile label contrast.** The artboard's `#E3F0E6` label on the `primary` tile is 4.29:1, under 4.5:1 for 12 sp text. The plan uses `onPrimary` (5.04:1) for both the value and the label of the "média geral" tile.
8. **Attention icon.** `LucideIcons.circleAlert` in `alertText`, before the "Ponto de atenção" title (the artboard has no icon; the spec asks for one).

## Data model changes

None. `schemaVersion` stays 3; no migration, no migration test. Metrics reads `habitsProvider` (non-deleted, active and archived, in the user's order) and `completedDatesProvider`. The export format does not change.

`data-model.md`, "Derived" table: the "Cross-habit rates, insights" row points at `features/metrics/domain/{completion_tally,metrics_period,metrics_summary,weekday_insight}.dart`, and a new row "Metrics tab aggregate" points at `features/habits/domain/metrics_board.dart`.

## Files

| Layer | File | Change |
|---|---|---|
| metrics / domain | `lib/features/metrics/domain/completion_tally.dart` | new: `int? completionPercent(int done, int counted)` (integer half up); `CompletionTally {done, counted}` with `zero`, `+`, `percent`, value equality |
| metrics / domain | `lib/features/metrics/domain/tracked_habit.dart` | new: `TrackedHabit {String id; bool Function(LocalDate) countsOn; Set<LocalDate> completedDates}`; `CompletionTally tallyOn(LocalDate date, LocalDate today)` (the habit-day rule: counts if `countsOn(date)`, not after today, and on today only if done) and `CompletionTally tallyIn(DateRange range, LocalDate today)` |
| metrics / domain | `lib/features/metrics/domain/date_range.dart` | new: `DateRange(first, last)` (asserts `first <= last`), `dates` (iterable), `contains`, `==` / `hashCode` |
| metrics / domain | `lib/features/metrics/domain/metrics_period.dart` | new: `enum MetricsPeriod {week, month, year}`; `List<DateRange> bucketsOf(MetricsPeriod, LocalDate today)` (oldest first); `List<DateRange> previousBucketsOf(...)`; `DateRange spanOf(List<DateRange>)` |
| metrics / domain | `lib/features/metrics/domain/metrics_summary.dart` | new: `MetricsPoint {DateRange bucket; CompletionTally tally; int? percent}`; `MetricsSummary.compute({List<TrackedHabit> habits, MetricsPeriod period, LocalDate today})` → `points`, `tally`, `percent`, `previousPercent`, `int? trend`, `int checkIns` (= `tally.done`), `Map<String, CompletionTally> byHabit`, `bool get hasData` |
| metrics / domain | `lib/features/metrics/domain/weekday_insight.dart` | new: `abstract final class InsightThresholds {lookbackWeeks = 8; minCountedDays = 3; minMissPercent = 50}`; `WeekdayInsight {String habitId; int weekday; int counted; int missed}`; `WeekdayInsight? findWeekdayInsight({List<TrackedHabit> habits /* active, user order */, LocalDate today})`. Miss rates are compared by cross-multiplying (no doubles) |
| habits / domain | `lib/features/habits/domain/metrics_board.dart` | new (details below): `MetricsHabitRow`, `MetricsInsight`, `MetricsBoard.from(...)` |
| metrics / application | `lib/features/metrics/application/metrics_providers.dart` | new: `MetricsPeriodController` (`keepAlive`, `build() => week`, `select(MetricsPeriod)`), `metricsBoardProvider` |
| habits / presentation | `lib/features/habits/presentation/metrics_screen.dart` | new: `MetricsScreen` (`ConsumerWidget`). Renders nothing until the first value (no spinner). One `ListView`: header → (no habits: `TodayEmptyState(noHabits)` and stop) → selector → tiles → chart card → "Por hábito" card → insight card (if any). Owns `_openDetail(habit)` (push `metricsHabitDetail`, archived snackbar on result) and `_openNew` |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_header.dart` | new: "Seu progresso" (`bodyMedium`, `textSecondary`) over "Métricas" (`headlineMedium`, w800, `Semantics(header: true)`) |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_period_selector.dart` | new: `MetricsPeriodSelector({selected, onSelected})`; `surfaceMuted` track, `AppRadius.md`, 4 dp padding; three `Expanded` segments ≥ 48 dp tall; selected = `surface` fill + soft shadow + `textPrimary`, others `textSecondary`; `Semantics(role: tabBar, label: "Período")`, each `Semantics(role: tab, selected:, button: true)` |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_summary_tiles.dart` | new: three `StatTile`s (average emphasised, trend, check-ins) with the labels and semantics below |
| habits / presentation | `lib/features/habits/presentation/widgets/stat_tiles.dart` | modify: `StatTile` gains `emphasized` (`primary` fill, `onPrimary` value and label, no border) and `semanticsLabel` (when set, replaces the merged text). Habit detail is unchanged |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_chart_card.dart` | new: title "Desempenho geral" + caption; `MetricsLineChart` (public, for tests) = `Semantics(label: summary, excludeSemantics: true)` around a `CustomPaint` 150 dp tall, then the point labels row (`FittedBox` each, so 12 month labels fit at 360 dp); without data: the guide lines only and "Seus dados aparecem aqui depois do primeiro dia." |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_chart_painter.dart` | new: `ChartGeometry.of(List<int?> percents, Size size)` → `List<List<Offset>> segments` (split at `null`), `Offset? last`, guide-line `y`s; `MetricsChartPainter` draws guides (`gardenSoil` 1 dp at 50/100%, `outlineStrong` baseline), "100%"/"50%" labels (`textSecondary`, via a `TextPainter` with strings passed in), per segment the area (`primarySoft`) and the line (`primary`, 3 dp, round joins), dots (`surface` fill, `primary` 2.5 dp stroke, r 4; the last point r 6 filled `primary`); a lone point between gaps is a dot only. `shouldRepaint` on data/colors |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_habit_list_card.dart` | new: "Por hábito" title; `MetricsHabitRowTile` (public) per row: `InkWell` ≥ 48 dp, name (w700, ellipsis), `FlameIcon` + streak count in `flameText` when streak ≥ 1, rate "92%" / "—"; a 10 dp bar (`gardenSoil` track, `HabitAccentColors.foreground(accent)` fill, `AppRadius.full`) with `widthFactor = percent / 100` (0 when `null`); `Semantics(button: true, label: …, excludeSemantics: true)`. Without active habits: "Nenhum hábito ativo." |
| habits / presentation | `lib/features/habits/presentation/widgets/metrics_insight_card.dart` | new: `alertBackground` card, `AppRadius.lg`; `circleAlert` icon (decorative) + "Ponto de atenção" (w700) and the body + suggestion, all `alertText`; merged semantics |
| habits / presentation | `lib/features/habits/presentation/habit_icon_visuals.dart` | modify: `String monthShortName(AppLocalizations, int month)` ("Mai" / "May") and `String metricsPointLabel(AppLocalizations, MetricsPeriod, DateRange bucket)` (weekday short / `weekLabel` of the Monday / month short) |
| metrics / presentation | `lib/features/metrics/presentation/metrics_screen.dart` | delete (placeholder) |
| app | `lib/app/router.dart` | modify: the Metrics branch builds `MetricsScreen` from `habits/presentation` with `routes: _habitRoutes()`; `AppRoutes.metricsNewHabit = '/metrics/habits/new'`, `AppRoutes.metricsHabitDetail(id)` |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys (below); `lib/l10n/gen/*` regenerated |
| docs | `docs/architecture/overview.md`, `data-model.md`, `docs/design/design-system.md` | modify: rule 8 (Metrics screen in `habits/presentation`, logic in `metrics/domain` + `habits/domain/metrics_board.dart` + `metrics/application`; detail routes under the three branches), folder sketch (`metrics/` = domain + application), derived-values table, chart/insight tokens |

No new color tokens: every color above already exists (`surfaceMuted`, `surface`, `primary`, `primarySoft`, `onPrimary`, `gardenSoil`, `outlineStrong`, `textSecondary`, `flameText`, `alertBackground`, `alertText`, habit accents). The artboard's baseline `#E2DACB` becomes `outlineStrong` (`#DCD3C3`).

### `metrics_board.dart` in detail

```dart
/// One "Por hábito" row.
final class MetricsHabitRow {
  final Habit habit;
  final int? percent;         // in the selected period; null = "—"
  final int streak;           // StreakCalculator, as on Today
}

/// The "Ponto de atenção" card.
final class MetricsInsight {
  final Habit habit;
  final int weekday;          // ISO, Monday = 1
}

final class MetricsBoard {
  factory from({
    required List<Habit> habits,                      // non-deleted, user order
    required Map<String, Set<LocalDate>> completedDates,
    required LocalDate today,
    required MetricsPeriod period,
  });
  final MetricsPeriod period;
  final LocalDate today;
  final bool hasHabits;                               // any non-deleted habit
  final MetricsSummary summary;                       // all non-deleted habits
  final List<MetricsHabitRow> rows;                   // active only, sorted
  final MetricsInsight? insight;                      // active only
}
```

Each `Habit` becomes `TrackedHabit(id: habit.id, countsOn: habit.countsOn, completedDates: completed[habit.id] ?? {})` inside `metrics_board.dart`; `habit.dart` does not change. Rows: `percent` from `summary.byHabit[id]`; stable sort by `percent` descending, `null` last (Dart's `List.sort` is not stable, so the sort key includes the input index). The insight receives active habits only, in the user's order, so its third tie rule is that order.

## Providers and state

| Provider | Type | Exposes |
|---|---|---|
| `metricsPeriodControllerProvider` | `Notifier<MetricsPeriod>` (`keepAlive: true`) | `build()` → `MetricsPeriod.week`; `select(MetricsPeriod)` |
| `metricsBoardProvider` | `Future<MetricsBoard>` (auto-dispose; the previous value kept while refreshing, as `agendaPageProvider`) | `MetricsBoard.from(habits: await habitsProvider.future, completedDates: await completedDatesProvider.future, today: await todayProvider.future, period: ref.watch(metricsPeriodControllerProvider))` |

Reused unchanged: `habitsProvider`, `completedDatesProvider`, `todayProvider` (midnight and resume re-emits, AC12), `habitActionsProvider` (archive undo).

A check-in made anywhere (Today, Habit detail, Agenda) changes `checkInsProvider` → `completedDatesProvider` → `metricsBoardProvider`, so Metrics is current when the user comes back (AC8). The branch stays mounted in the shell's indexed stack, so the provider stays alive while another tab is shown.

## l10n keys

Each key has an `@key` description in `app_pt.arb`. Plurals use `=1` / `other`, plus `=0` where the count can be 0.

Reused: `navMetrics` (title), `todayEmptyTitle`, `todayEmptyBody`, `habitFormCreate`, `habitDetailStatPercent` ("92%", also the chart's "100%" / "50%"), `habitDetailStatEmpty` ("—"), `weekdayShort` (Semana labels), `habitDetailWeekDateFormat` (Mês labels), `habitArchivedSnackbar`, `commonUndo`.

| Key | pt-BR | en-US |
|---|---|---|
| `metricsSubtitle` | Seu progresso | Your progress |
| `metricsPeriodSelectorLabel` | Período | Period |
| `metricsPeriodTab(period)` select | week{Semana} month{Mês} year{Ano} | week{Week} month{Month} year{Year} |
| `metricsPeriodName(period)` select | week{semana} month{mês} year{ano} | week{week} month{month} year{year} |
| `monthShort(month)` select | m1{Jan} m2{Fev} m3{Mar} m4{Abr} m5{Mai} m6{Jun} m7{Jul} m8{Ago} m9{Set} m10{Out} m11{Nov} m12{Dez} | m1{Jan} … m12{Dec} |
| `metricsAverageLabel` | média geral | overall average |
| `metricsAverageSemantics(value)` | Média geral: {value} | Overall average: {value} |
| `metricsTrendUp(points)` | +{points} | +{points} |
| `metricsTrendDown(points)` | −{points} | −{points} |
| `metricsTrendFlat` | 0 | 0 |
| `metricsTrendLabel(period)` select | week{pts vs. semana passada} month{pts vs. mês anterior} year{pts vs. ano anterior} | week{pts vs. last week} month{pts vs. previous month} year{pts vs. previous year} |
| `metricsTrendChange(direction, points)` select + plural | up: =1{mais 1 ponto} other{mais {points} pontos} · down: =1{menos 1 ponto} other{menos {points} pontos} · flat: sem variação | up: =1{up 1 point} other{up {points} points} · down: =1{down 1 point} other{down {points} points} · flat: no change |
| `metricsTrendComparedTo(period)` select | week{em relação à semana passada} month{em relação ao mês anterior} year{em relação ao ano anterior} | week{compared with last week} month{compared with the previous month} year{compared with the previous year} |
| `metricsTrendSemantics(change, comparedTo)` | Variação: {change} {comparedTo} | Change: {change} {comparedTo} |
| `metricsTrendSemanticsEmpty` | Variação: sem dados | Change: no data |
| `metricsCheckInsLabel(count)` plural | =1{check-in} other{check-ins} | =1{check-in} other{check-ins} |
| `metricsCheckInsSemantics(count)` plural | =0{0 check-ins} =1{1 check-in} other{{count} check-ins} | =0{0 check-ins} =1{1 check-in} other{{count} check-ins} |
| `metricsChartTitle` | Desempenho geral | Overall performance |
| `metricsChartCaption` | % de hábitos cumpridos | % of habits done |
| `metricsChartPoint(label, percent)` | {label} {percent}% | {label} {percent}% |
| `metricsChartPointEmpty(label)` | {label} sem dados | {label} no data |
| `metricsChartSemantics(period, points)` | Desempenho geral, {period}: {points} | Overall performance, {period}: {points} |
| `metricsChartEmpty` | Seus dados aparecem aqui depois do primeiro dia. | Your data shows up here after your first day. |
| `metricsByHabitTitle` | Por hábito | By habit |
| `metricsNoActiveHabits` | Nenhum hábito ativo. | No active habits. |
| `metricsHabitRate(percent)` | {percent}% de conclusão | {percent}% completion |
| `metricsHabitRateEmpty` | sem dados de conclusão | no completion data |
| `metricsHabitStreak(count)` plural | =0{sem sequência} =1{sequência de 1 dia} other{sequência de {count} dias} | =0{no streak} =1{1-day streak} other{{count}-day streak} |
| `metricsHabitRowLabel(name, rate, streak)` | {name}: {rate}, {streak}. Abrir detalhes. | {name}: {rate}, {streak}. Open details. |
| `metricsInsightTitle` | Ponto de atenção | Needs attention |
| `metricsInsightWeekday(day)` select | mon{às segundas} tue{às terças} wed{às quartas} thu{às quintas} fri{às sextas} sat{aos sábados} sun{aos domingos} | mon{on Mondays} … sun{on Sundays} |
| `metricsInsightBody(name, onWeekday)` | “{name}” é o hábito que mais escapa {onWeekday}. | “{name}” is the habit you miss most {onWeekday}. |
| `metricsInsightSuggestion` | Que tal planejar esse dia com mais carinho? | How about planning that day with extra care? |

The chart summary joins the points with ", " (as `scheduleSummary` does). The month names come from `monthShort`, not `DateFormat.MMM`, because pt-BR `MMM` gives "out." (lower case, with a dot). If `metricsTrendChange`'s nested select + plural is rejected by gen-l10n, it splits into `metricsTrendUpPoints`, `metricsTrendDownPoints` (plurals) and `metricsTrendNoChange`, with no change in behaviour.

## New dependencies

None. The chart is a `CustomPainter` (see Approach). `intl` and `lucide_icons_flutter` are already there.

## Test plan

Helpers reused: `seedHabit` (its `clock` sets the archive instant), `seedCheckIns`, `FakeClock`, `pumpHabloomApp`, `pumpInApp`, `reveal` / `revealAndTap`, `settle`. New in `test/helpers/metrics.dart`: `openMetrics(tester)` (taps the Métricas tab, settles), `findHabitRow(String name)` (`MetricsHabitRowTile` by habit name) and `trackedDaily(...)` / `trackedOn(...)` builders for `TrackedHabit` tables.

Default clock: 2026-10-15 09:00 (Thursday). Semana = 9–15 Oct (labels Sex … Qui, as the artboard); Mês = 7 Sep … 18 Oct (Mondays 07/09 … 12/10); Ano = Nov 2025 … Oct 2026.

| AC | Test type | Test file / what it checks |
|---|---|---|
| AC1 | unit (table) | `test/features/metrics/domain/tracked_habit_test.dart`: `tallyOn` for (countsOn, date vs today, checked) → (done, counted): past scheduled checked (1,1) / unchecked (0,1); today checked (1,1) / unchecked (0,0); tomorrow checked (0,0); not counting but checked (0,0). `metrics_board_test.dart`: a habit with a check-in before its start, on an unscheduled weekday and on/after its archive date changes neither `checkIns` nor any rate |
| AC2 | unit (table) | `test/features/metrics/domain/completion_tally_test.dart`: (0,0) null; (0,3) 0; (3,3) 100; (1,8) 13 (12.5 up); (1,3) 33; (2,3) 67; (5,8) 63 (62.5 up); (1,200) 1 (0.5 up); (1,201) 0. `metrics_summary_test.dart`: pooled ≠ average of points (bucket A 1/1, bucket B 1/4 → 40%, not 63%) |
| AC3 | unit | `test/features/metrics/domain/metrics_period_test.dart`: week = 7 one-day ranges ending today, previous = the 7 before; month on a Thursday, a Monday and a Sunday today = 6 Monday-start weeks, last contains today, previous = the 6 before; year in October and in January (crosses the year) = 12 months, last is the current month, previous = the 12 before. `metrics_summary_test.dart`: a bucket with no counted habit-day has `percent == null` (before the first start date; a day with no scheduled habit) |
| AC4 | unit | `metrics_summary_test.dart`: 80% vs 74% → `trend == 6`; 70 vs 73 → −3; equal → 0; previous empty → null; current empty → null; `checkIns` counts done habit-days, including today, excluding check-ins where the habit does not count |
| AC5 | unit | `test/features/habits/domain/metrics_board_test.dart`: rows use the selected period (a habit 100% this week, 50% this month); order 92, 86, 71, `null` with ties (two at 71) in user order; archived and deleted habits absent from rows but present in `summary`; a habit created today and unchecked → `percent == null`; streaks equal `TodayBoard`'s for the same inputs |
| AC6 | unit (table) | `test/features/metrics/domain/weekday_insight_test.dart`: window is `today − 56 … today − 1` (today's miss ignored; a miss 57 days ago ignored); 2 counted Fridays never qualify; 3 counted 1 missed (33%) does not, 2 missed (67%) does; exactly 50% qualifies; highest rate wins; tie on rate → more misses; then user order; then earlier weekday; archived habits are not passed in (board test); none qualifying → `null` |
| AC7 | widget | `test/features/habits/presentation/metrics_screen_test.dart`: open Metrics → "Semana" selected; tiles, 7 chart labels "Sex … Qui", rows match seeded data; tap "Mês" → labels "07/09 … 12/10", tile and row values change; tap "Ano" → 12 labels "Nov … Out"; trend label follows the period |
| AC8 | widget | Metrics open, then on Today check a habit → back on Metrics: "check-ins" +1, rate tile and that row change; edit yesterday in Habit detail (from Today) → chart's yesterday point changes (asserted through the chart's semantics label); toggle a past Friday in the Agenda so a pair crosses the threshold → the insight card appears |
| AC9 | widget | Select "Mês", tap a row → `HabitDetailScreen` for that habit (route `/metrics/habits/:id`); back → Metrics with "Mês" selected. Edit opened from that detail lands on `/metrics/habits/:id/edit`. Archive from there → snackbar "Hábito arquivado"; the row disappears; "Desfazer" brings it back |
| AC10 | widget | Seed "Treinar 30 minutos" daily with 6 of the last 8 Fridays missed → card text "“Treinar 30 minutos” é o hábito que mais escapa às sextas. Que tal planejar esse dia com mais carinho?"; with no qualifying pair → no `MetricsInsightCard` |
| AC11 | widget | No habits → "Nenhum hábito ainda", body, "Criar hábito"; no selector, tiles or chart; tap → `HabitFormScreen` at `/metrics/habits/new`; save → back on Metrics with the selector. One habit created today, unchecked → tiles "—", "—", "0", chart shows "Seus dados aparecem aqui depois do primeiro dia.", row with "—" and an empty bar. Only archived habits → "Nenhum hábito ativo." with tiles still computed from their past days |
| AC12 | widget + provider | `FakeClock` at 2026-10-15 23:59, Metrics open on "Semana" → advance 2 min + `pump`: labels now "Sáb … Sex"; 15 Oct's unchecked habit, not counted before midnight, now counts as missed and lowers the rate; 16 Oct's unchecked habits are not counted; on "Mês" on Sunday 2026-10-18 23:59 → the buckets shift to start 14/09. `test/features/metrics/application/metrics_providers_test.dart`: `metricsBoardProvider` re-emits with the new `today`; the period stays selected |
| AC13 | widget | `test/features/habits/presentation/metrics_accessibility_test.dart`: tab bar labelled "Período", three tabs with `SemanticsRole.tab`, the selected one `isSelected`; each tab ≥ 48 dp tall; tiles read "Média geral: 92%", "Variação: mais 6 pontos em relação à semana passada", "22 check-ins" (and the empty forms "Média geral: —", "Variação: sem dados"); chart reads "Desempenho geral, semana: Sex 20%, Sáb 60%, Dom sem dados, …"; a row reads "Ler 10 páginas: 92% de conclusão, sequência de 35 dias. Abrir detalhes." (`isButton`, height ≥ 48); `meetsGuideline(androidTapTargetGuideline)` and `labeledTapTargetGuideline` at 412 dp; at 360 dp, "Ano" has no overflow |
| AC14 | unit + widget | `check_arb_parity_test.dart` covers the new keys; `app_localization_test.dart` formats `metricsCheckInsSemantics`, `metricsHabitStreak` and `metricsTrendChange` at 0, 1 and 3 in pt and en; en-US smoke test of Metrics ("Your progress", "Week", "pts vs. last week", "By habit", "… on Fridays."); the existing checks keep `app_colors.dart` the only file with hex literals and the strings free of emoji |

Supporting tests:
- `test/features/metrics/domain/date_range_test.dart`: `dates` across a month end, `contains`, equality.
- `test/features/habits/presentation/widgets/metrics_chart_painter_test.dart`: `ChartGeometry` for `[20, 60, null, 80]` → two segments (2 points, 1 point), x evenly spaced with 8 dp padding, y of 0% / 50% / 100% on the baseline and guide lines; all `null` → no segments; `last` is the last non-null point.
- `metrics_providers_test.dart`: initial period `week`; `select(month)` survives the screen being disposed (keep-alive).
- `stat_tiles_test.dart`: `emphasized` colors; `semanticsLabel` replaces the merged label; Habit detail tiles unchanged.
- `app_test.dart` / router: `/metrics/habits/new` opens New habit (not a detail for id "new"); `/today` and `/agenda` routes unchanged.

## Risks and mitigations

- **Year period cost.** Each emission walks 2 × 365 days × habits for the tiles and chart, plus 56 × habits for the insight. With 20 habits that is about 16k cheap predicate calls, well under a frame. No cache. If profiling in `/verify` says otherwise, the per-day tallies can be computed once and shared by both periods.
- **Rounding mismatches.** Integer half up in `completionPercent` could differ by 1 from `HabitStats` (Dart `round()` on doubles) for a habit on Habit detail versus a row on Metrics, but only when the periods are the same, which they are not (Habit detail covers the whole history). The difference is documented; no change to `HabitStats`.
- **`SemanticsRole.tab`** requires the parent `tabBar` role, and the engine asserts on invalid role trees. Mitigation: the accessibility test pumps the selector and runs the semantics guideline checks; if the roles misbehave on a TalkBack check in `/verify`, the fallback is `selected` + `inMutuallyExclusiveGroup` on plain buttons.
- **Chart label crowding.** 12 month labels at 360 dp leave about 26 dp each; "Fev" fits at `labelSmall`, and `FittedBox` scales down rather than overflowing. Covered by the 360 dp test.
- **`habits/presentation` keeps growing** (three tabs). See spec point 1.
- **Router change touches every branch.** Mitigation: the existing Today and Agenda router tests run in the same task as the router change.

## Implementation notes

Where the code differs from (or adds to) the plan above:

- **`metricsCheckInsLabel`** uses `=0{check-ins} =1{check-in} other{check-ins}`, not only `=1` / `other`: gen-l10n maps `=1` to the CLDR `one` category, which in pt also matches 0, so "0 check-in" was shown. Same rule as the other plurals that can be 0.
- **`metricsTrendChange`** works as one nested select + plural; no split was needed.
- **`insightWeekdayPhrase(l10n, weekday)`** in `habit_icon_visuals.dart` maps the ISO weekday to `metricsInsightWeekday`, as `weekdayShortName` does. The insight card shows the body and the suggestion as two `Text`s (no string concatenation) inside one `MergeSemantics`.
- **`ChartGeometry.pointXs(count, width)`** is public and shared by the painter and the label row, so each label is centred under its point (a `Stack` of `Positioned` labels as wide as the step between points, each in a `FittedBox`). `MetricsChartPainter` takes a `MetricsChartStyle` value (colors, label style, "100%" / "50%" strings), so `shouldRepaint` compares data and style. The "100%" / "50%" labels sit right-aligned above their guide lines.
- **`MetricsLineChart`** wraps both the drawing and the labels row in the single `Semantics(label: summary, excludeSemantics: true)`, so the labels are not read twice.
- **`MetricsHabitRowTile`** is `Semantics(container: true, button: true, onTap:, excludeSemantics: true)` around an `InkWell(excludeFromSemantics: true)`, like `GardenDayCell`: without `container`, a single row merged with the "Por hábito" header.
- **`StatTile(semanticsLabel:)`** wraps the tile in `Semantics(container: true, excludeSemantics: true)`; `emphasized` sets the `Card` color to `primary` and a borderless `RoundedRectangleBorder(AppRadius.md)`.
- **Selector segments** are `Semantics(role: tab, selected:, button: true)` around a transparent `Material` + `Ink` (`surface` fill and `outlineStrong` shadow when selected) + `InkWell`; the tab roles work, so the `inMutuallyExclusiveGroup` fallback was not needed.
- **`MetricsPeriodController.select`** keeps the method form (passed as the selector's callback) with an `ignore: use_setters_to_change_properties`.
- `core/widgets/placeholder_view.dart` and `placeholderComingSoon` are no longer used by any screen; they are left in place for a later clean-up.
