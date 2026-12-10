# 004. Agenda: garden calendar: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/004-agenda-garden`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. This spec has **no data task**: there are no schema changes (`schemaVersion` stays 3, no migration). As in specs 001–003, the theme tokens (T8) and the ARB keys (T9) come before presentation, because AGENTS.md rules 9 and 10 forbid string literals and raw colors in widgets; the l10n task near the end (T23) is the en-US and plural check. There are no goldens (plan › Approach); their place is taken by the accessibility tests and the manual emulator check (T24).

## Domain (pure Dart, test first)

- [x] T1. `YearMonth`
  - Do: write `test/core/time/year_month_test.dart` first: `YearMonth(2026, 13)` and `YearMonth(2026, 0)` throw; `of(LocalDate(2026, 10, 15))` is 2026-10; `firstDay` / `lastDay` / `daysInMonth` for Oct 2026 (31), Feb 2027 (28), Feb 2028 (29), Apr 2026 (30); `plusMonths(1)` from 2026-12 → 2027-01, `plusMonths(-1)` from 2027-01 → 2026-12, `plusMonths(-13)` from 2026-10 → 2025-09; `contains` true on the 1st and last day, false on the day before / after; `isBefore` / `isAfter` / `compareTo` across a year boundary; `==` / `hashCode`; `toString` is `2026-10`. Implement `lib/core/time/year_month.dart`.
  - Verify: `flutter test test/core/time/year_month_test.dart` passes.

- [x] T2. `Habit.archivedOn` and `Habit.countsOn` (AC2, habit part)
  - Do: extend `test/features/habits/domain/habit_test.dart` first: `archivedOn` is `null` for an active habit and the local date of `archivedAt` otherwise, including an instant built as a local `DateTime` at 23:50 (no day shift); `countsOn` is false before the start date, false on an unscheduled weekday, true on a scheduled day before `archivedOn`, false on `archivedOn` and after; an active habit counts on every scheduled day from its start. Add `archivedOn` (via `toLocal()`, as `Clock.today()`) and `countsOn` to `lib/features/habits/domain/habit.dart`.
  - Verify: `flutter test test/features/habits/domain/habit_test.dart` passes.

- [x] T3. `GardenLevel` (AC1)
  - Do: write `test/features/agenda/domain/garden_level_test.dart` first (table): (0,3) and (0,0) soil; (1,3), (2,5), (1,10) sprout; (1,2), (2,4), (3,5), (4,5) leaves; (1,1), (5,5) flower; `GardenThresholds.sproutMinDone == 1` and `leavesMinFraction == 0.5`. Implement `lib/features/agenda/domain/garden_level.dart` (`GardenLevel`, `GardenThresholds`, `GardenLevel.of({done, total})`).
  - Verify: `flutter test test/features/agenda/domain/garden_level_test.dart` passes.

- [x] T4. `monthGridCells` (AC4, grid part)
  - Do: write `test/features/agenda/domain/month_grid_test.dart` first (table): Oct 2026 → 3 leading `null`s, 35 cells; Feb 2027 (starts on Monday) → 0 leading, 28 cells, no padding; Feb 2028 → 29 dates; Mar 2026 (starts on Sunday) → 6 leading; for every case the non-null cells are every date of the month in order and the length is a multiple of 7. Implement `lib/features/agenda/domain/month_grid.dart`.
  - Verify: `flutter test test/features/agenda/domain/month_grid_test.dart` passes.

- [x] T5. `AgendaRange` (AC6, domain part)
  - Do: write `test/features/agenda/domain/agenda_page_test.dart` first, `AgendaRange` group: habits started 2026-08-10 (archived) and 2026-10-01, today 2026-10-15 → first 2026-08, last 2026-10; no habits → 2026-10..2026-10; a habit started today → current month only; `clamp` of 2026-07 → 2026-08, of 2026-11 → 2026-10, of 2026-09 → unchanged. Implement `AgendaRange` in `lib/features/agenda/domain/agenda_page.dart`.
  - Verify: `flutter test test/features/agenda/domain/agenda_page_test.dart` passes.

- [x] T6. `AgendaPage` aggregate (AC2–AC4, AC11, domain part)
  - Do: extend `agenda_page_test.dart` first (today 2026-10-15): `cells` follow `monthGridCells` with a `GardenDay` per date; `progress` counts only habits that `countsOn` the date — a check-in on an unscheduled day, before the start and on/after the archive date changes neither `done` nor `total` (AC2); a habit archived 2026-10-10 counts on 9 Oct and not on 10 or 11 Oct, and with `archivedAt: null` counts on all (AC11); for today `progress == TodayBoard.from(TodaySections.from(habits, today), completed, today).progress` for a mix (daily, Mon/Wed/Fri, archived today, archived last week, future start) (AC3); `isToday` only on 15 Oct, `isFuture` from 16 Oct with `level == null`; `floweredDays` counts only `flower` dates ≤ today (a past `leaves` date and today `flower` included correctly) (AC4); `selected` details: rows in user order, `done` / `missed` (past) / `pending` (today) / `scheduled` (future), `editable` equals `CheckInWindow.canEdit` (8 Oct yes, 7 Oct no, archived no, future no), `hasEditableRows`; `selected == null` when the selected date is `null` or outside the month; the month is clamped into the range; `canShowPrevious` / `canShowNext` at both ends; `hasHabits`. Implement the rest of `agenda_page.dart` (`GardenDay`, `AgendaRowState`, `AgendaRow`, `DayDetails`, `AgendaPage.from`).
  - Verify: `flutter test test/features/agenda/domain/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|/data/|/application/|/presentation/" lib/features/agenda/domain` finds nothing; `rg "features/agenda" lib/features/habits/domain lib/features/checkins/domain` finds nothing.

## Data

No task: no schema change, no new DAO or repository method (plan › Data model changes). The Agenda reads the existing `habits` and `check_ins` streams.

## Application

- [x] T7. `AgendaViewController` and `agendaPageProvider` (AC6, AC14, provider part)
  - Do: write `test/features/agenda/application/agenda_providers_test.dart` first (in-memory DB + `FakeClock` at 2026-10-15 09:00): the initial view is 2026-10 with today selected; `showPreviousMonth` → 2026-09, `selected == null`; `showNextMonth` back → 2026-10 with today selected; `select(2026-10-20)` (future) is kept; `agendaPageProvider` emits a page for seeded habits and check-ins, emits again after `checkInActions.toggle(habit, today − 1)` with the new `progress`, and after crossing midnight with the new `today` (month unchanged); a view month past the range (oldest habit deleted) gives a clamped page. Implement `lib/features/agenda/application/agenda_providers.dart` (`AgendaView`, auto-dispose notifier, auto-dispose `Future` provider keeping the previous value while refreshing, as `todayBoardProvider`). Run build_runner.
  - Verify: `flutter test test/features/agenda/application/` passes.

## Theme and strings (before presentation)

- [x] T8. Garden color tokens
  - Do: extend `test/app/theme/app_theme_test.dart` first: `HabloomColors` has `gardenSoil` (`#F1ECE2`), `gardenSprout` (`#DCEBDF`) and `gardenLeaves` (`#A9D0B5`); `lerp` / `copyWith` include them; contrast `textSecondary` on `gardenSoil` ≥ 4.5, `primaryText` on `gardenSprout` and on `gardenLeaves` ≥ 4.5, `onPrimary` on `primary` ≥ 4.5. Implement in `lib/app/theme/app_colors.dart` and `habloom_colors.dart`.
  - Verify: `flutter test test/app/theme/` passes; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart'` finds nothing.

- [x] T9. ARB keys (AC17, keys part)
  - Do: extend `test/app/app_localization_test.dart` first: `agendaCellProgress` (total 1 and 5), `agendaCellScheduled`, `agendaDayScheduled` at 1 and 3, and `agendaFloweredDays` at 0, 1 and 7, in pt and en, give the plan's text (no "1 dias", "0 dia florido", "1 days"); `agendaLevelLegend` / `agendaLevelName` for the four levels; `agendaDayMonth` gives "15 de outubro" / "October 15"; `agendaToday` gives "Hoje, …" / "Today, …". Add every key from the plan's l10n table to `lib/l10n/app_pt.arb` (with `@key` descriptions and typed placeholders) and `app_en.arb`; plurals use `=0` (where the count can be 0) / `=1` / `other`, never `one`. Run `flutter gen-l10n`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Presentation

- [x] T10. `FlowerIcon` shared widget
  - Do: write `test/core/widgets/flower_icon_test.dart` first: `FlowerIcon()` paints a 22×22 `CustomPaint`, `FlowerIcon(size: 40)` is 40×40, and it is excluded from semantics; `HabloomLogo` still announces "Habloom" once and contains a `FlowerIcon`. Move `_FlowerPainter` from `lib/core/widgets/habloom_logo.dart` into `lib/core/widgets/flower_icon.dart` and use it in the logo.
  - Verify: `flutter test test/core/widgets/` passes (plus any existing logo tests in `test/app/`).

- [x] T11. Extract `CheckCircle` from `CheckToggle`
  - Do: extend `test/features/habits/presentation/widgets/check_toggle_test.dart` first: `CheckCircle(checked: true)` shows the filled `primary` circle with the check icon, `checked: false` the empty outline, `muted: true` the muted outline; existing `CheckToggle` cases (size, labels, haptic, visuals) keep passing unchanged. Refactor `widgets/check_toggle.dart` so `CheckToggle` wraps a public `CheckCircle`.
  - Verify: `flutter test test/features/habits/presentation/` passes (no visual or semantics change on Today and Habit detail).

- [x] T12. Date helpers `dayMonth` and `monthName`
  - Do: extend `test/features/habits/presentation/habit_icon_visuals_test.dart` first: `dayMonth(l10n, 2026-10-15)` → "15 de outubro" / "October 15"; `monthName(l10n, 2026-10)` → "outubro" / "October"; `longDate` unchanged. Add both to `habit_icon_visuals.dart`.
  - Verify: `flutter test test/features/habits/presentation/habit_icon_visuals_test.dart` passes.

- [x] T13. `GardenHeader` (AC6, header part)
  - Do: write `test/features/habits/presentation/widgets/garden_header_test.dart` first: "Seu jardim de hábitos" above "Outubro de 2026"; two `IconButton`s with tooltips/labels "Mês anterior" / "Próximo mês", each 48×48; `canShowPrevious: false` → previous `onPressed == null`, same for next; taps call `onPrevious` / `onNext` once. Implement `widgets/garden_header.dart` (`DateFormat.yMMMM(locale)` + `toBeginningOfSentenceCase`).
  - Verify: `flutter test test/features/habits/presentation/widgets/garden_header_test.dart` passes.

- [x] T14. `GardenDayCell` (AC5, AC16, cell part)
  - Do: write `test/features/habits/presentation/widgets/garden_day_cell_test.dart` first, feeding hand-built `GardenDay`s: each level's tile color (`gardenSoil` / `gardenSprout` / `gardenLeaves` / `primary`) and icon (none / `LucideIcons.sprout` / `LucideIcons.leaf` / `FlowerIcon`); future → no fill, 1 dp `outline` border, `textSecondary` number; today → dashed ring painter present; selected → solid `textPrimary` ring and no dashed ring; semantics label "Quarta, 14 de outubro: 3 de 5 hábitos, folhas", today "Hoje, Quinta, 15 de outubro: …", no habit "…: nenhum hábito programado", future "…: 4 hábitos programados", `isButton`, `isSelected` when selected; tap calls `onTap(date)`; inside a 43 dp wide column the hit area is the full column × 52 dp and nothing overflows. Implement `widgets/garden_day_cell.dart` (with the private `_DashedRingPainter`).
  - Verify: `flutter test test/features/habits/presentation/widgets/garden_day_cell_test.dart` passes.

- [x] T15. `GardenCalendarCard` and `GardenLegend` (AC4, AC5, widget part)
  - Do: write `test/features/habits/presentation/widgets/garden_calendar_card_test.dart` first: header "S T Q Q S S D"; for October 2026, 31 `GardenDayCell`s, 3 empty leading slots, the 1st in the Thursday column; tapping a cell calls `onSelect(date)`; at 360 dp no overflow. Write `garden_legend_test.dart`: four entries "Terra", "Broto", "Folhas", "Flor", each with its swatch look. Implement `widgets/garden_calendar_card.dart` and `widgets/garden_legend.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/garden_calendar_card_test.dart test/features/habits/presentation/widgets/garden_legend_test.dart` passes.

- [x] T16. `DayDetailsCard` (AC7, AC9, AC10, widget part)
  - Do: write `test/features/habits/presentation/widgets/day_details_card_test.dart` first, feeding hand-built `DayDetails`: past day → title "Quarta, 14 de outubro", "3 de 5", rows in order, done ones `CheckCircle(checked: true)`, missed names in `textSecondary`; today → "Hoje, 15 de outubro" and pending empty circles; editable rows use `CheckToggle` ("Marcar como feito: Ler" / "Desmarcar: Ler") and the hint "Toque no círculo para marcar" shows only when `hasEditableRows`; read-only rows have no button semantics and announce "Ler: cumprido" / "não cumprido" / "pendente"; future → "2 programados" / "1 programado", decorative empty circle, no hint; archived row shows "Arquivado"; `null` details → "Toque em um dia para ver seus hábitos."; no rows → "Nenhum hábito programado neste dia." and no count; tapping a circle calls `onToggle(habit)`, tapping the name area calls `onOpen(habit)`. Implement `widgets/day_details_card.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/day_details_card_test.dart` passes.

- [x] T17. `FloweredDaysBanner` (AC13, widget part)
  - Do: write `test/features/habits/presentation/widgets/flowered_days_banner_test.dart` first: (7, Oct 2026) → "7 dias floridos em outubro"; 1 → "1 dia florido em outubro"; 0 → "Nenhum dia florido em outubro ainda"; second line "Cada dia completo faz seu jardim crescer."; `primarySoft` background, `primaryText` text, a 40 dp `FlowerIcon`; one merged semantics node. Implement `widgets/flowered_days_banner.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/flowered_days_banner_test.dart` passes.

- [x] T18. Routes under both branches and the Agenda screen shell (AC5, AC6, AC15)
  - Do: add `test/helpers/agenda.dart` (`openAgenda(tester)`, `findDayCell(LocalDate)`). Extend `test/app/app_test.dart` first: `/agenda/habits/new` opens New habit (not a detail for id "new"); `/agenda/habits/:id` opens Habit detail; `/today/...` routes unchanged; Edit from a `/today` detail lands on `/today/habits/:id/edit`. Write `test/features/habits/presentation/agenda_screen_test.dart` first: open Agenda → "Outubro de 2026", 15 Oct is selected with the today ring, seeded past dates show their level, 16 Oct on have no fill (AC5); "Mês anterior" twice → "Agosto de 2026" and the button is disabled, "Próximo mês" disabled in October, both disabled with no habits (AC6); no habits → "Nenhum hábito ainda", the body, "Criar hábito", no banner, tap → `HabitFormScreen` at `/agenda/habits/new`, save → today's cell `soil` with 1 habit (AC15); no spinner before the first value. Update `home_shell_test.dart` for the new screen. Implement `_habitRoutes()`, `AppRoutes.agendaHabitDetail` / `agendaNewHabit` in `lib/app/router.dart`; change `_openEdit` in `habit_detail_screen.dart` to `'${GoRouterState.of(context).matchedLocation}/edit'`; implement `habits/presentation/agenda_screen.dart` (header, calendar, legend, details, banner, wired to `agendaViewControllerProvider` / `agendaPageProvider`); delete `lib/features/agenda/presentation/agenda_screen.dart`.
  - Verify: `flutter test test/app/ test/features/habits/presentation/` passes (all spec 001–003 tests included).

- [x] T19. Selecting days and the day details on the screen (AC7, AC10, AC11, screen part)
  - Do: extend `agenda_screen_test.dart` first: 5 daily habits, 3 checked on 14 Oct → tap 14 Oct → "Quarta, 14 de outubro", "3 de 5", five rows in order (AC7); tap 20 Oct (Tuesday) with a daily, a Mon/Wed/Fri and an archived habit → "1 programado", one row, no `CheckToggle`, no hint; 21 Oct → "2 programados" (AC10); habit archived by `seedHabit` with a clock at 2026-10-10 09:00 → 9 Oct lists it with "Arquivado", read-only; 10 Oct does not; restore via `HabitActions` → 10 Oct lists it (AC11); going to September selects nothing and shows "Toque em um dia para ver seus hábitos."; back to October selects today. Fix wiring if the tests expose gaps.
  - Verify: `flutter test test/features/habits/presentation/agenda_screen_test.dart` passes.

- [x] T20. Toggling from the Agenda and the banner (AC8, AC9, AC13, screen part)
  - Do: extend `agenda_screen_test.dart` first: tap 14 Oct, tap an unchecked circle → a live check-in for 2026-10-14; after `pump`: "4 de 5", the cell's level changes, the banner count changes, one `lightImpact` recorded; the Today tab's streak label reflects it; Habit detail opened from the row shows 14 Oct done; tap again → the row has `deleted_at` set (AC8); 7 Oct, 16 Oct and an archived habit's row on 5 Oct have no `CheckToggle` and tapping their circles writes nothing; 8 Oct is editable (AC9); seeds with 7 / 1 / 0 flower dates ≤ 15 Oct → the three banner texts, and September shows its own count (AC13). Implement `_toggle(habit, date)` (haptic + `checkInActions.toggle`, catching `CheckInNotEditableException`).
  - Verify: `flutter test test/features/habits/presentation/agenda_screen_test.dart` passes.

- [x] T21. Habit detail from the Agenda, back and archive (AC12)
  - Do: extend `agenda_screen_test.dart` first: go to September, tap 20 Sep, tap a row's name → `HabitDetailScreen` for it; back → "Setembro de 2026" with 20 Sep selected; Editar from that detail opens `HabitFormScreen` and back returns to the detail; archive from that Edit → back on the Agenda with "Hábito arquivado" and "Desfazer", which restores it; delete → the habit disappears from the day details. Implement `_openDetail(habit)` (push `agendaHabitDetail`, archived snackbar on the result).
  - Verify: `flutter test test/features/habits/presentation/` passes.

- [x] T22. Midnight rollover and accessibility (AC14, AC16)
  - Do: extend `agenda_screen_test.dart` first: `FakeClock` at 2026-10-15 23:59, one of two habits checked today → advance 2 min + `pump`: the today ring is on 16 Oct, 15 Oct shows its level as a past day and its unchecked row is `missed`, 16 Oct is `soil` with editable rows, 8 Oct is no longer editable, the month is still October; at 2026-10-31 23:59 → after midnight the month stays October and "Próximo mês" becomes enabled (AC14). Write `test/features/habits/presentation/agenda_accessibility_test.dart` at 412 dp: `matchesSemantics` for a past, today, no-habit and future cell; each cell's hit area ≥ 48 dp tall and as wide as its column; month buttons labelled; editable circles 48×48 with "Marcar como feito: Ler" / "Desmarcar: Ler"; read-only "Ler: cumprido"; `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline` and `textContrastGuideline`; `FlowerIcon` not in the semantics tree; at 360 dp no overflow (AC16). Fix widgets if any check fails.
  - Verify: `flutter test test/features/habits/presentation/agenda_screen_test.dart test/features/habits/presentation/agenda_accessibility_test.dart` passes.

## l10n

- [x] T23. en-US copy and plurals (AC17)
  - Do: add an en-US smoke test to `agenda_screen_test.dart` with device locale `en_US`: "Your habit garden", "October 2026", "Previous month" / "Next month", legend "Soil", "Sprout", "Leaves", "Flower", "7 days in bloom in October", a cell label "Wednesday, October 14: 3 of 5 habits, leaves", the day title "Today, October 15" and "Tap the circle to mark". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/core/widgets` finds no string literals.

## Manual check (in place of goldens / integration)

- [x] T24. Emulator check
  - Do: on an Android emulator (`flutter run`), at 360 dp and 412 dp widths: layout against the **Agenda** artboard (with the spec's listed differences); browse back to the first month and forward; tap past, today and future days; toggle yesterday, light haptic, the cell, count and banner update at once and Today / Habit detail reflect it; open a detail from a row and come back to the same month and day; today and selected rings are visible on a flower day; soil vs sprout vs leaves read apart (if not, darken `gardenSprout`, plan › Risks); TalkBack reads cells, month buttons and circles; no emoji anywhere.
  - Verify: findings noted in the PR description, and any fixes made with tests.
  - Done 2026-12-09 on an API 37 emulator (pt-BR, 4 daily habits since 25 Sep imported from a backup), during spec 009 (PR #10, after PR #5 was merged). All checks passed. Finding: at 360 dp a long month title ("Dezembro de 2026") wrapped to two lines; fixed in `garden_header.dart` (one line, scales down) with a `garden_header_test.dart` case for every month in pt-BR and en-US at text ×1 and ×2. Pre-start days of the first month show as `soil` with "nenhum hábito programado", as the spec says (total = 0). Haptics checked through the existing `agenda_screen_test` (`lightImpact`), not felt; TalkBack checked through the accessibility tree labels, not listened to.

## Docs and final

- [x] T25. Docs
  - Do: `docs/architecture/overview.md`: rule 8 (Agenda screen in `habits/presentation`, logic in `agenda/domain` + `agenda/application`, detail routes under both branches) and the folder sketch. `docs/architecture/data-model.md`: "Derived" table (daily progress stays in `habits/domain`; garden level in `agenda/domain/garden_level.dart`; per-date progress and flowered days in `agenda_page.dart`). `docs/design/design-system.md`: the three garden tokens and the outside-ring rule. `docs/specs/README.md`: spec 004 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T26. Final: run `/verify 004`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and paste the output. Walk through AC1–AC17 against the tests above and the T24 emulator check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 004` report with real command outputs; every AC ticked.
