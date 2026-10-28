# 004. Agenda: garden calendar: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

The Agenda tab replaces the placeholder. It adds no tables and stores no derived values ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)). One pure aggregate, `AgendaPage` (in `agenda/domain`), is built from the habits stream, the completed dates, `todayProvider` and a small view state (shown month + selected date). It holds the month grid, each date's progress and garden level, the flowered-days count, the browsable range and the selected day's details. Toggling a row calls the existing `CheckInActions.toggle(habit, date)`. Drift emits, and the Agenda, Today and Habit detail all recompute from the same providers.

Key decisions:

- **Garden logic in `agenda/domain` + `agenda/application`; the screen in `habits/presentation`.** The screen needs `HabitIconTile`, `CheckToggle`, `TodayEmptyState`, `longDate` and `weekdayLetter`, all in `habits/presentation/`. AGENTS.md rule 4 forbids importing another feature's `presentation/`, and `core/` cannot hold them because they need `habits/domain` types. This is the same situation and the same answer as spec 003 (Habit detail lives in `habits/`). So:
  - `agenda/domain`: garden level, month grid, `AgendaPage`. Pure Dart; imports `habits/domain` (`Habit`, `DailyProgress`) and `checkins/domain` (`CheckInWindow`). Neither of those imports `agenda/`, so there is no cycle.
  - `agenda/application`: the view-state notifier and `agendaPageProvider`.
  - `habits/presentation/agenda_screen.dart` + `widgets/garden_*`: the screen. It talks to `agenda/application` (allowed by rule 4, like `habits_providers.dart` reading `checkins/application`).
  - `lib/features/agenda/presentation/` (the placeholder) is deleted. `overview.md` rule 8 is extended to say so. No rule changes, so no ADR. The alternative is in "Spec points to confirm" (point 1).
- **"Counts on a date" lives on `Habit`.** `Habit.archivedOn` (the local date of `archivedAt`, via `toLocal()`, the same conversion as `Clock.today()`) and `Habit.countsOn(date) => isScheduledOn(date) && (archivedOn == null || date.isBefore(archivedOn!))`. A habit archived today does not count today, which matches `TodaySections` (archived habits are not in "Seus hábitos"), so the Agenda's today equals Today's `DailyProgress` (AC3). `TodayBoard` is not changed. A test pins the equivalence.
- **`DailyProgress` stays in `habits/domain`.** `agenda/domain` reuses it (`done`, `total`), so no move is needed. The `data-model.md` note "spec 004 may move it" is resolved as "stays".
- **Garden level from named thresholds.** `GardenLevel.of(done, total)` with `GardenThresholds.sproutMinDone = 1` and `GardenThresholds.leavesMinFraction = 0.5`. Leaves is `done >= total * leavesMinFraction` (inclusive half). Flower is `total >= 1 && done == total`.
- **A month value object in `core/time`.** `YearMonth` (year, month): `of(LocalDate)`, `firstDay`, `lastDay`, `plusMonths`, `contains`, `compareTo`, value equality. It is the family key and the unit of navigation. It sits beside `LocalDate` because it is a plain calendar value.
- **Routes under the Agenda branch.** `HabitDetailScreen` and `HabitFormScreen` are today only reachable at `/today/habits/...`. Pushing those from the Agenda branch would cross `StatefulShellRoute` branches. The router builds the same `habits/new` and `habits/:habitId` (+ `edit`) subtree under both `/today` and `/agenda`, from one helper. `AppRoutes.agendaHabitDetail(id)` and `AppRoutes.agendaNewHabit` are added. Habit detail opens Edit at `'${GoRouterState.of(context).matchedLocation}/edit'`, so it stays in the branch it was opened from. The Agenda branch's navigator stays mounted under the root route, so the shown month and selected day survive the round trip (AC12).
- **View state in a notifier, not in the widget.** `AgendaView {YearMonth month, LocalDate? selected}`. `build()` reads `clockProvider.today()` → current month, today selected. `showPreviousMonth` / `showNextMonth` select today when they land on the current month (clock read at call time), else nothing. `select(date)` selects any real date in the shown month, future ones included. Midnight does not touch it (the month stays). `todayProvider` re-emits and `agendaPageProvider` recomputes today's outline, levels and editable rows (AC14).
- **Clamping lives in the domain.** `AgendaPage.from` clamps the view's month into the range [month of earliest `startDate` of non-deleted habits (archived included), current month]. With no habits the range is the current month only. `canShowPrevious` / `canShowNext` come from it. A month past the range (for example after deleting the oldest habit) shows the nearest end.
- **Editing.** Each row carries `editable = CheckInWindow.canEdit(habit, date, today)` (already false for archived habits, future dates and dates older than 7 days). Editable circles are `CheckToggle` (48×48, labels, light haptic). The screen catches `CheckInNotEditableException` (a tap that crossed midnight) and does nothing, as on Habit detail.
- **The flower accent becomes a shared widget.** `HabloomLogo`'s private `_FlowerPainter` moves to `core/widgets/flower_icon.dart` as `FlowerIcon(size)` (decorative, like `FlameIcon`). The logo uses it, and so do the flower cell, the legend and the banner.
- **No goldens**, for the same cross-OS reason as specs 002 and 003. Looks are checked with finders and decoration/semantics assertions.

### Spec points to confirm

1. **Screen location.** This plan puts the Agenda screen in `habits/presentation/`, as spec 003 did with Habit detail. The alternative is an ADR (0008) that allows other features' `presentation/` to import a small public set of habit widgets (`HabitIconTile`, `CheckToggle`, `TodayEmptyState`, the date/weekday helpers), so the screen could stay in `agenda/presentation/`. Spec 005 (Metrics) will need the same widgets, so the question comes back there. This plan picks no ADR now. If `habits/presentation` starts to hold several tabs, an ADR in spec 005 can move them all at once.
2. **Today and selected outlines on a flower day.** The artboard draws today as a dashed `primary` outline, which disappears on the `primary` flower fill. The plan draws both outlines as a 2 dp ring **outside** the tile with a 2 dp gap, so they sit on the card's `surface`: today dashed `primary` (5.04:1), selected solid `textPrimary` (13.78:1; wins over today's).
3. **Future-day number color.** The artboard's `#9AA39D` is 2.59:1 on `surface`. The plan uses `textSecondary` (5.59:1) with a 1 dp `outline` border and no fill. "Muted" then comes from the missing fill, not from the number.
4. **Future rows in day details.** The spec says future rows have "no state". The plan shows an empty `outlineStrong` circle that is decorative (excluded from semantics), and the row is announced by name only.
5. **Selection across midnight.** The selected date stays as it is. If today was selected at 23:59, after midnight the same date (now yesterday) stays selected, and the dashed outline moves to the new today.
6. **Archiving from a detail opened in the Agenda.** When Habit detail returns `HabitFormResult.archived`, the Agenda shows the same "Hábito arquivado" snackbar with "Desfazer" as Today (reused keys and action). The spec does not say; the plan does this for consistency. A deleted habit just disappears from the day details.
7. **Leaves icon.** The plan uses `LucideIcons.leaf` for `leaves` and `LucideIcons.sprout` for `sprout`. The artboard's custom two-leaf sprout is not in Lucide; a `CustomPainter` can replace it later with no other change.

## Data model changes

None. `schemaVersion` stays 3; there is no migration and no migration test. The Agenda reads the existing `habits` stream (`watchAll`, active and archived) and the `check_ins` stream (`watchAll`). The export format does not change.

`data-model.md`, "Derived" table:
- Daily progress: "stays in `habits/domain/daily_progress.dart`; the Agenda reuses it for every date";
- Garden level: `features/agenda/domain/garden_level.dart`; per-date progress and flowered days: `features/agenda/domain/agenda_page.dart`.

## Files

| Layer | File | Change |
|---|---|---|
| core / time | `lib/core/time/year_month.dart` | new: `YearMonth(year, month)` (throws outside 1..12), `factory of(LocalDate)`, `firstDay`, `lastDay`, `daysInMonth`, `plusMonths(int)`, `contains(LocalDate)`, `isBefore` / `isAfter`, `compareTo`, `==` / `hashCode`, `toString` (`yyyy-MM`) |
| core / widgets | `lib/core/widgets/flower_icon.dart` | new: `FlowerIcon({double size = 22})`, the logo's 5-petal painter (`logoPetal`, `logoCenter`, `flameDeep` stroke), inside `ExcludeSemantics` |
| core / widgets | `lib/core/widgets/habloom_logo.dart` | modify: use `FlowerIcon(size: 20)`; `_FlowerPainter` removed |
| habits / domain | `lib/features/habits/domain/habit.dart` | modify: `LocalDate? get archivedOn`, `bool countsOn(LocalDate date)` |
| agenda / domain | `lib/features/agenda/domain/garden_level.dart` | new: `enum GardenLevel {soil, sprout, leaves, flower}`; `abstract final class GardenThresholds {sproutMinDone = 1; leavesMinFraction = 0.5}`; `static GardenLevel of({required int done, required int total})` |
| agenda / domain | `lib/features/agenda/domain/month_grid.dart` | new: `List<LocalDate?> monthGridCells(YearMonth month)`: `firstDay.weekday - 1` leading `null`s, every date, trailing `null`s up to a multiple of 7 |
| agenda / domain | `lib/features/agenda/domain/agenda_page.dart` | new (details below): `GardenDay`, `AgendaRowState`, `AgendaRow`, `DayDetails`, `AgendaRange`, `AgendaPage.from(...)` |
| agenda / application | `lib/features/agenda/application/agenda_providers.dart` | new: `AgendaView` value, `AgendaViewController` notifier, `agendaPageProvider` |
| habits / presentation | `lib/features/habits/presentation/agenda_screen.dart` | new: `AgendaScreen` (`ConsumerWidget`). Renders nothing until the first value (no spinner). One `ListView`: header → calendar card → legend → day details card → banner (no banner with no habits). Owns `_toggle(habit, date)` (catches `CheckInNotEditableException`), `_openDetail(habit)` (push `agendaHabitDetail`, archived snackbar on result) and `_openNew` |
| habits / presentation | `lib/features/habits/presentation/widgets/garden_header.dart` | new: subtitle + month title (`DateFormat.yMMMM(locale)` + `toBeginningOfSentenceCase`, e.g. "Outubro de 2026" / "October 2026"); two `IconButton`s (`LucideIcons.chevronLeft` / `chevronRight`, 48×48, tooltips/labels "Mês anterior" / "Próximo mês", `onPressed: null` at the ends) |
| habits / presentation | `lib/features/habits/presentation/widgets/garden_calendar_card.dart` | new: weekday header (`weekdayLetter` 1..7) and a 7-column grid of `GardenDayCell`, empty `SizedBox` for `null` cells |
| habits / presentation | `lib/features/habits/presentation/widgets/garden_day_cell.dart` | new: `GardenDayCell` (public so tests can find it). Full column width × 52 dp target (`InkResponse`), the tile inset 4 dp. Fill/number/icon per level (tokens below); future: no fill, 1 dp `outline`, `textSecondary` number. Today: dashed ring (private `_DashedRingPainter`); selected: solid ring. `Semantics(button: true, selected: …, label: …)` |
| habits / presentation | `lib/features/habits/presentation/widgets/garden_legend.dart` | new: 4 entries (swatch = a small tile in the level's look, with its icon) + label |
| habits / presentation | `lib/features/habits/presentation/widgets/day_details_card.dart` | new: title, count / "N programados", hint, rows (`DayDetailsRow`: `HabitIconTile`, name, "Arquivado" under it when archived, then `CheckToggle` when editable, else a read-only `CheckCircle`). The name area is an `InkWell` → `onOpen`. Also the "no date selected" and "no habit on this day" texts |
| habits / presentation | `lib/features/habits/presentation/widgets/flowered_days_banner.dart` | new: `primarySoft` card, `FlowerIcon(size: 40)`, count line + `todayProgressCompleteBody`, both `primaryText`; merged semantics |
| habits / presentation | `lib/features/habits/presentation/widgets/check_toggle.dart` | modify: extract the circle visuals into a public `CheckCircle({checked, muted})`; `CheckToggle` wraps it (no visual change). Read-only rows use `CheckCircle` in `Semantics(label: "<nome>: cumprido")` |
| habits / presentation | `lib/features/habits/presentation/habit_detail_screen.dart` | modify: `_openEdit` pushes `'${GoRouterState.of(context).matchedLocation}/edit'` instead of `AppRoutes.editHabit(id)` |
| habits / presentation | `lib/features/habits/presentation/habit_icon_visuals.dart` | modify: `String dayMonth(AppLocalizations, LocalDate)` ("15 de outubro" / "October 15") and `String monthName(AppLocalizations, YearMonth)` ("outubro" / "October"), next to `longDate` |
| agenda / presentation | `lib/features/agenda/presentation/agenda_screen.dart` | delete (placeholder) |
| app | `lib/app/router.dart` | modify: `_habitRoutes()` builds `habits/new` and `habits/:habitId` (+ `edit`) on the root navigator; mounted under `/today` and `/agenda`. `AppRoutes.agendaHabitDetail(id)`, `AppRoutes.agendaNewHabit`. The Agenda branch builds `AgendaScreen` from `habits/presentation` |
| theme | `lib/app/theme/app_colors.dart`, `habloom_colors.dart` | new tokens (below) |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys (below); `lib/l10n/gen/*` regenerated |
| docs | `docs/architecture/overview.md`, `data-model.md`, `docs/design/design-system.md` | modify: rule 8 (Agenda screen in `habits/presentation`, logic in `agenda/`; detail routes under both branches), folder sketch (`agenda/` = domain + application), derived-values locations, garden tokens and outline rule |

### `agenda_page.dart` in detail

```dart
/// One date of the shown month.
final class GardenDay {
  final LocalDate date;
  final bool isToday;
  final bool isFuture;
  final DailyProgress progress;   // done/total of habits counted on the date
  final GardenLevel? level;       // null for future dates
}

enum AgendaRowState { done, missed, pending, scheduled }

final class AgendaRow {
  final Habit habit;
  final AgendaRowState state;
  final bool editable;            // CheckInWindow.canEdit(habit, date, today)
}

final class DayDetails {
  final GardenDay day;
  final List<AgendaRow> rows;     // habits counted on the date, user order
  bool get hasEditableRows;
}

final class AgendaRange {
  final YearMonth first;          // month of the earliest startDate, or current
  final YearMonth last;           // current month
  factory from(List<Habit> habits, LocalDate today);
  YearMonth clamp(YearMonth month);
}

final class AgendaPage {
  factory from({
    required List<Habit> habits,                     // non-deleted, user order
    required Map<String, Set<LocalDate>> completedDates,
    required LocalDate today,
    required YearMonth month,
    required LocalDate? selected,
  });
  final YearMonth month;                             // clamped into range
  final AgendaRange range;
  final List<GardenDay?> cells;                      // monthGridCells order
  final int floweredDays;                            // flower dates ≤ today
  final DayDetails? selected;                        // null: none, or outside month
  final bool hasHabits;
  bool get canShowPrevious => month.isAfter(range.first);
  bool get canShowNext => month.isBefore(range.last);
}
```

Per date: `counted = habits.where((h) => h.countsOn(date))`; `done = counted.where((h) => completed[h.id]?.contains(date) ?? false)`. Row state: done if checked; else `scheduled` if the date is after today, `pending` if it is today, `missed` otherwise. A check-in on a date where the habit does not count is never read (AC2).

### New color tokens

From the Agenda artboard. Contrast was computed for each pair (WCAG).

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `gardenSoil` | `#F1ECE2` | `soil` tile and swatch; number `textSecondary` | 4.74 |
| `gardenSprout` | `#DCEBDF` | `sprout` tile; number and icon `primaryText` | 6.42 |
| `gardenLeaves` | `#A9D0B5` | `leaves` tile; number and icon `primaryText` | 4.67 |

Reused tokens:
- `flower` tile: `primary` fill, `onPrimary` number (5.04), plus `FlowerIcon`;
- future cell: no fill, 1 dp `outline`, `textSecondary` number (5.59 on `surface`);
- today ring: 2 dp dashed `primary` (5.04 on `surface`); selected ring: 2 dp solid `textPrimary`;
- banner: `primarySoft` background, `primaryText` text (6.75);
- missed row name: `textSecondary`; check circles: as Today.

Adjacent tints are close (soil vs sprout 1.05:1, sprout vs leaves 1.37:1). Levels are told apart by the icon (none / sprout / leaves / flower), the legend and each cell's label, not by tint alone.

## Providers and state

| Provider | Type | Exposes |
|---|---|---|
| `agendaViewControllerProvider` | `Notifier<AgendaView>` (auto-dispose; the tab stays mounted in the shell's indexed stack) | `AgendaView {YearMonth month, LocalDate? selected}`. `build()`: today's month, today selected. `showPreviousMonth()`, `showNextMonth()`: move one month; select today if the new month is the current one (clock read at call time), else `null`. `select(LocalDate)` |
| `agendaPageProvider` | `Future<AgendaPage>` (auto-dispose; same pattern as `todayBoardProvider`, the previous value kept while refreshing) | `AgendaPage.from(habits: await habitsProvider.future, completedDates: await completedDatesProvider.future, today: await todayProvider.future, month: view.month, selected: view.selected)` |

The month buttons check `canShowPrevious` / `canShowNext` before calling the notifier, and the notifier does not know the range. The domain clamps the month, so a stale view never shows an empty range.

Reused unchanged: `habitsProvider`, `completedDatesProvider`, `todayProvider`, `checkInActionsProvider.toggle`, `habitActionsProvider` (archive undo, as Today).

## l10n keys

Each key has an `@key` description in `app_pt.arb`. Plurals use `=1` / `other`, plus `=0` where the count can be 0 (spec 003 note: pt CLDR `one` also matches 0).

Reused: `weekdayLetter`, `weekdayLong` / `dateLong` (via `longDate`), `habitCheckInMark`, `habitCheckInUnmark`, `habitDetailCellState` (done / missed / pending), `habitDetailArchived`, `todayEmptyTitle`, `todayEmptyBody`, `habitFormCreate`, `todayProgressCompleteBody`, `habitArchivedSnackbar`, `commonUndo`.

The month title needs no key: `DateFormat.yMMMM(locale)` gives "outubro de 2026" / "October 2026", made sentence case. Month names inside sentences come from `DateFormat.MMMM(locale)` ("outubro" / "October").

| Key | pt-BR | en-US |
|---|---|---|
| `agendaSubtitle` | Seu jardim de hábitos | Your habit garden |
| `agendaPreviousMonth` | Mês anterior | Previous month |
| `agendaNextMonth` | Próximo mês | Next month |
| `agendaLevelLegend(level)` select | soil{Terra} sprout{Broto} leaves{Folhas} flower{Flor} | soil{Soil} sprout{Sprout} leaves{Leaves} flower{Flower} |
| `agendaLevelName(level)` select | soil{terra} sprout{broto} leaves{folhas} flower{flor} | soil{soil} sprout{sprout} leaves{leaves} flower{flower} |
| `agendaDayMonth(day, month)` | {day} de {month} | {month} {day} |
| `agendaToday(date)` | Hoje, {date} | Today, {date} |
| `agendaCellProgress(date, done, total, level)` plural on `total` | =1: {date}: {done} de 1 hábito, {level} · other: {date}: {done} de {total} hábitos, {level} | =1: {date}: {done} of 1 habit, {level} · other: {date}: {done} of {total} habits, {level} |
| `agendaCellNoHabits(date)` | {date}: nenhum hábito programado | {date}: no habits scheduled |
| `agendaCellScheduled(date, count)` plural | =1: {date}: 1 hábito programado · other: {date}: {count} hábitos programados | =1: {date}: 1 habit scheduled · other: {date}: {count} habits scheduled |
| `agendaDayCount(done, total)` | {done} de {total} | {done} of {total} |
| `agendaDayScheduled(count)` plural | =1: 1 programado · other: {count} programados | =1: 1 scheduled · other: {count} scheduled |
| `agendaTapCircleHint` | Toque no círculo para marcar | Tap the circle to mark |
| `agendaSelectDayHint` | Toque em um dia para ver seus hábitos. | Tap a day to see your habits. |
| `agendaNoHabitsOnDay` | Nenhum hábito programado neste dia. | No habits scheduled on this day. |
| `agendaRowStateLabel(name, state)` | {name}: {state} | {name}: {state} |
| `agendaFloweredDays(count, month)` plural | =0: Nenhum dia florido em {month} ainda · =1: 1 dia florido em {month} · other: {count} dias floridos em {month} | =0: No days in bloom in {month} yet · =1: 1 day in bloom in {month} · other: {count} days in bloom in {month} |

Day details title: `agendaToday(dayMonth)` for today ("Hoje, 15 de outubro"), otherwise `longDate` ("Quarta, 14 de outubro"). Cell label date: `longDate`, prefixed with `agendaToday` for today.

## New dependencies

None. `intl` (`DateFormat`, `toBeginningOfSentenceCase`) and `lucide_icons_flutter` are already there. The dashed ring is a small `CustomPainter`; no `dotted_border` package.

## Test plan

Helpers reused: `seedHabit` (its `clock` sets the archive instant), `seedCheckIns`, `FakeClock`, `pumpHabloomApp`, `pumpInApp`, `reveal` / `revealAndTap`, `haptics.dart`, `openDetail`. New in `test/helpers/agenda.dart`: `openAgenda(tester)` (taps the Agenda tab, settles) and `findDayCell(LocalDate)` (`GardenDayCell` by date).

Default widget-test clock: 2026-10-15 09:00 (a Thursday); October 2026 starts on a Thursday (3 leading empty cells, as on the artboard).

| AC | Test type | Test file / what it checks |
|---|---|---|
| AC1 | unit (table) | `test/features/agenda/domain/garden_level_test.dart`: (0,3)/(0,0) soil; (1,3)/(2,5) sprout; (1,2)/(3,5)/(4,5) leaves; (1,1)/(5,5) flower; plus (2,4) leaves (exact half) and (1,10) sprout |
| AC2 | unit | `test/features/habits/domain/habit_test.dart`: `countsOn` false before the start date, on an unscheduled weekday, on and after `archivedOn`, true the day before `archivedOn`; `archivedOn` from a UTC instant late in the local day. `agenda_page_test.dart`: a check-in on an unscheduled day, before the start and after the archive date changes neither `done` nor `total`; a restored habit (`archivedAt: null`) counts on every scheduled date |
| AC3 | unit | `agenda_page_test.dart`: for today, `progress == TodayBoard.from(TodaySections.from(habits, today), completed, today).progress` for a mix (daily, Mon/Wed/Fri, archived today, archived last week, future start); today unchecked rows are `pending`, past ones `missed`; future dates have `level == null` and rows `scheduled` |
| AC4 | unit (table) | `test/features/agenda/domain/month_grid_test.dart`: Oct 2026 (3 leading, 35 cells), Feb 2027 (starts on Monday, 28 cells, no padding), Feb 2028 (leap, 29 days), Mar 2026 (starts on Sunday, 6 leading); every non-null date in order, length a multiple of 7. `agenda_page_test.dart`: `floweredDays` counts only `flower` dates ≤ today (a complete future date is not possible; a past `leaves` date and today `flower` are) |
| AC5 | widget | `test/features/habits/presentation/agenda_screen_test.dart`: open Agenda → "Outubro de 2026"; 15 Oct cell is selected and has the today ring (`GardenDayCell.isToday`, `selected` semantics); seeded past dates show their level (fill color + sprout/leaf icon / `FlowerIcon`); 16 Oct onwards have no fill |
| AC6 | widget + unit | `agenda_page_test.dart`: `AgendaRange` from habits started 2026-08-10 (archived) and 2026-10-01 → Aug..Oct; no habits → Oct..Oct; `clamp`. Widget: tap "Mês anterior" twice → "Agosto de 2026", the button is disabled (`onPressed == null`); "Próximo mês" disabled in October; with no habits both disabled. `agenda_providers_test.dart`: back to the current month selects today; another month selects nothing |
| AC7 | widget | Seed 5 daily habits, 3 checked on 14 Oct; tap 14 Oct → "Quarta, 14 de outubro", "3 de 5", five rows in the user's order, 3 `CheckCircle(checked: true)`, the 2 missed names in `textSecondary` |
| AC8 | widget | Tap 14 Oct (yesterday), tap the unchecked circle → a live check-in for 2026-10-14 exists; after `pump`: "4 de 5", the cell's level changes (sprout/leaves → leaves/flower as seeded), banner count changes; one light haptic. Today tab: the habit's streak label reflects the new day. Habit detail (opened from the row): the 14 Oct grid cell is done. Tap again → row soft-deleted (`deleted_at` set) |
| AC9 | widget | 7 Oct (today − 8), 16 Oct (future) and an archived habit's row on 5 Oct: no `CheckToggle`, no button semantics on the circle; tapping the circle writes no check-in. 8 Oct (today − 7) is still editable |
| AC10 | widget | Tap 20 Oct (a Tuesday) with a daily and a Mon/Wed/Fri habit and one archived → "1 programado", one row (daily), no `CheckToggle`, no hint "Toque no círculo para marcar"; 21 Oct → "2 programados" |
| AC11 | unit + widget | `agenda_page_test.dart`: habit archived 2026-10-10 → counts on 9 Oct, not on 10 or 11 Oct; `restore` → counts on all. Widget (habit archived by `seedHabit` with a clock at 2026-10-10 09:00): 9 Oct shows the row with "Arquivado", read-only; 10 Oct does not list it; restore through `HabitActions` → 10 Oct lists it |
| AC12 | widget | Go back to September, tap 20 Sep, tap the row name → `HabitDetailScreen` for that habit; back → "Setembro de 2026" with 20 Sep selected. Also: Edit from that detail opens `HabitFormScreen` and back returns to the detail (route under `/agenda`) |
| AC13 | widget + unit | Seed 7 / 1 / 0 complete dates ≤ 15 Oct → "7 dias floridos em outubro", "1 dia florido em outubro", "Nenhum dia florido em outubro ainda"; a past month (September) shows its own count |
| AC14 | widget + provider | `FakeClock` at 2026-10-15 23:59, Agenda open, today checked on one of two habits → advance 2 min + `pump`: the today ring is on 16 Oct; 15 Oct shows `sprout`/`leaves` as a past day (its unchecked row now `missed`); 16 Oct shows `soil` and its rows are editable; 8 Oct is no longer editable; the month is still October. Also at 2026-10-31 23:59 → the month stays October and "Próximo mês" becomes enabled. `agenda_providers_test.dart`: `agendaPageProvider` re-emits with the new `today` |
| AC15 | widget | No habits → "Nenhum hábito ainda", the body, "Criar hábito", no banner; tap it → `HabitFormScreen` (route `/agenda/habits/new`); save → back on the Agenda, today's cell is `soil` with 1 habit |
| AC16 | widget | `test/features/habits/presentation/agenda_accessibility_test.dart`: `matchesSemantics` for a past cell ("Quarta, 14 de outubro: 3 de 5 hábitos, folhas", `isButton`), today ("Hoje, Quinta, 15 de outubro: …", `isSelected`), a no-habit date ("…: nenhum hábito programado"), a future date ("…: 2 hábitos programados"); each cell's hit area ≥ 48 dp tall and as wide as its column (`tester.getSize`); month buttons labelled "Mês anterior" / "Próximo mês"; editable circles 48×48 with "Marcar como feito: Ler" / "Desmarcar: Ler"; read-only circle "Ler: cumprido"; `meetsGuideline(androidTapTargetGuideline)` and `labeledTapTargetGuideline`, at 412 dp; at 360 dp, no overflow |
| AC17 | unit + widget | `check_arb_parity_test.dart` covers the new keys; `app_localization_test.dart` formats each new plural at 0, 1 and 3 in pt and en (no "1 dias", "0 dia florido"); en-US smoke test of the Agenda ("October 2026", "Your habit garden", "Previous month", "7 days in bloom in October", legend "Soil … Flower"); `app_colors` stays the only file with hex literals (existing check); no emoji (strings test) |

Supporting tests:
- `test/core/time/year_month_test.dart`: `plusMonths` across Dec → Jan and back, `-13`; `firstDay` / `lastDay` / `daysInMonth` including Feb in leap years; `contains`; equality and ordering; invalid month throws.
- `test/core/widgets/flower_icon_test.dart`: paints, is excluded from semantics; `HabloomLogo` still announces "Habloom" once.
- `agenda_providers_test.dart`: the initial view is today's month with today selected; `select` a future date; the page clamps a month past the range.
- `check_toggle_test.dart`: unchanged visuals after extracting `CheckCircle`.
- `app_test.dart` / router: `/agenda/habits/new` opens New habit (not a detail for id "new"); `/today/...` routes unchanged; Edit opened from a `/today` detail still lands on `/today/habits/:id/edit`.
- Agenda archived snackbar: archive from a detail opened in the Agenda → "Hábito arquivado", "Desfazer" restores it.

## Risks and mitigations

- **Cross-branch navigation.** Detail and Edit now exist under two branches. Mitigation: one `_habitRoutes()` helper so both stay identical; Edit's path is derived from the detail's own `matchedLocation`; the router tests above, plus the existing spec 003 tests still opening Edit from Today.
- **`toLocal()` in `Habit.archivedOn` depends on the device time zone.** This matches how `Clock.today()` derives the local date, so "archived today" and "today" agree. Tests build `archivedAt` from a local `DateTime`, so they pass in any CI time zone; one test uses an instant near local midnight.
- **Recompute cost.** Each emission walks ≤ 31 dates × habits, plus the selected day's rows. This is negligible next to Today's streak walks. No cache.
- **Close tints between levels** (soil vs sprout 1.05:1). Levels are also told apart by the icon, the legend and the label. If it reads poorly on a device during `/verify`, the tint of `sprout` can be darkened without other changes.
- **Today and selected rings outside the tile** take 4 dp of each cell. At 360 dp the column is about 43 dp, so the tile is about 35 dp wide and 44 dp tall, which still fits the number and a 20 dp icon. A widget test at 360 dp checks for no overflow.
- **`habits/presentation` keeps growing** (Today, Habit detail, now Agenda). See spec point 1; spec 005 is the natural moment for an ADR if Metrics needs the same widgets.
- **Spec 003 tests that open Edit** go through the changed `_openEdit`. Mitigation: run the full suite in the same task as the router change.

## Implementation notes

Where the code differs from (or adds to) the plan above:

- **`AgendaViewController.show(YearMonth)`** is public. The month buttons call `show(page.month ± 1)`, stepping from the page's clamped month, so a view month left outside the range (the oldest habit deleted) never needs extra taps. `showPreviousMonth` / `showNextMonth` stay and call it. `select(date)` also shows the date's month.
- **Haptic.** `CheckToggle` already gives the light haptic, so the screen's `_toggle(habit, date)` only calls `checkInActions.toggle` and swallows `CheckInNotEditableException` (one `lightImpact` per tap, as on Today).
- **`CheckCircle(muted: true)`** uses an `outlineStrong` border: the decorative circle of future rows (spec point 4).
- **`GardenTile`** (public, in `garden_day_cell.dart`) draws a level's look and is shared by the calendar cell and the legend swatches.
- **Month buttons** are `IconButton`s whose tooltip is their accessible name (semantics `tooltip`, which `labeledTapTargetGuideline` accepts).
- The `GardenDayCell` today ring is a `CustomPaint` foreground painter (`_DashedRingPainter`); the selected ring is a foreground `DecoratedBox` border.
