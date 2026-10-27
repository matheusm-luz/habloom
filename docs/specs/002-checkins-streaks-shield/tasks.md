# 002. Check-ins, streaks and shield: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/002-checkins-streaks-shield`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. As in spec 001, the theme tokens (T15) and the ARB keys (T16) come before presentation, because AGENTS.md rules 9 and 10 forbid string literals and raw colors in widgets; the l10n task near the end (T27) is the en-US and plural check. This spec has no goldens (see the plan's test plan: painters are tested with the `paints` matcher). Their place is taken by the accessibility tests and the manual emulator check (T28).

## Domain (pure Dart, test first)

- [x] T1. `ShieldLevel` (AC8, policy part)
  - Do: write `test/features/streaks/domain/shield_test.dart` first (table-driven): `ShieldLevel.forStreak` for 0 → `null`, 1 → `sprouting`, 20 → `sprouting`, 21 → `growing`, 65 → `growing`, 66 → `formed`, 400 → `formed`; `size` is 2 / 3 / 4; a negative streak throws `ArgumentError`. Watch it fail. Implement `lib/features/streaks/domain/shield.dart`.
  - Verify: `flutter test test/features/streaks/domain/shield_test.dart` passes.

- [x] T2. Streak test DSL and `StreakCalculator` core walk (AC7, AC10)
  - Do: add `test/helpers/streak_cases.dart`: `streakCase('d d m', today: …, todayChecked: …)` turns a token string (`d` done, `m` miss, `x` × N repeat, e.g. `d×21`) into a `startDate`, a daily `isScheduled` predicate and a `Set<LocalDate>` ending the day before `today`. Write `test/features/streaks/domain/streak_calculator_test.dart` first: AC7 table (`d d m` → streak 2, at risk, 1 left; `d d m m` → 0, not at risk; `d m d` → 2, not at risk); AC10 (`d d` + today unchecked → 2, not at risk; + today checked → 3; `d m` + today checked → 2, not at risk); empty history → streak 0, best 0, no shield; `m m d` → 1 (misses before any done change nothing). Implement `lib/features/streaks/domain/streak_calculator.dart` (`StreakStatus` with `shieldLevel`, `shieldSize`, `atRisk`, `missesLeft`; `StreakCalculator.compute`).
  - Verify: `flutter test test/features/streaks/domain/streak_calculator_test.dart` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|features/" lib/features/streaks` finds nothing.

- [x] T3. `StreakCalculator` shield boundaries, best streak, archive (AC8, AC11, AC19, engine part)
  - Do: extend `streak_calculator_test.dart` first: AC8 (`d×20 m m` → 0; `d×21 m m` → 21, at risk, 1 left; `d×21 m m m` → 0; `d×65 m m m` → 0; `d×66 m m m` → 66, at risk, 1 left; `d×66 m m m m` → 0; `d×66 m` → 3 left); AC11 (`d×5 m m d d` → streak 2, best 5; `d×3 m d×4` → 7, best 7; a seeded loop over 200 random sequences asserts `best ≥ streak` and `best ≥` every intermediate streak, recomputed on each prefix); AC19 (`d×5 m m` → streak 0, best 5). Fix the implementation if any case fails.
  - Verify: `flutter test test/features/streaks/domain/` passes.

- [x] T4. `StreakCalculator` scheduled days, start date, future check-ins, schedule change (AC9, AC12, engine part)
  - Do: extend `streak_calculator_test.dart` first with a Mon/Wed/Fri predicate: a Tuesday and Thursday without check-ins are not misses; a check-in on a Tuesday adds nothing; check-ins before `startDate` are ignored; a check-in dated tomorrow adds nothing, and the same case with `today + 1` counts it; AC12: the same completed dates under daily vs Mon/Wed/Fri predicates give the expected different streaks. Add regression cases across 2026-02-28 → 2026-03-01 and across a DST change date. Fix the implementation if any case fails.
  - Verify: `flutter test test/features/streaks/domain/` passes.

- [x] T5. `CheckIn`, `completedDatesByHabit` and `CheckInRepository` interface
  - Do: write `test/features/checkins/domain/completed_dates_test.dart` first: empty input → empty map; check-ins of two habits are grouped by `habitId`; duplicate dates collapse into one set entry. Implement freezed `lib/features/checkins/domain/check_in.dart`, `completed_dates.dart` and `check_in_repository.dart` (doc comments: `watchAll` emits live rows of every habit; `toggle` returns the new state and restores a soft-deleted row before inserting). Run build_runner.
  - Verify: `flutter test test/features/checkins/domain/` passes; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|/data/" lib/features/checkins/domain` finds nothing.

- [x] T6. `CheckInWindow` (AC13, domain part)
  - Do: write `test/features/checkins/domain/check_in_window_test.dart` first (table-driven, Mon/Wed/Fri habit and a daily habit): today ✓, today − 1 ✓, today − 7 ✓, today − 8 ✗, tomorrow ✗, a date before `startDate` ✗, an unscheduled weekday inside the window ✗, a scheduled weekday inside the window ✓. Implement `lib/features/checkins/domain/check_in_window.dart` (`CheckInWindow.days = 7`, `canEdit`, `CheckInNotEditableException`).
  - Verify: `flutter test test/features/checkins/domain/check_in_window_test.dart` passes.

- [x] T7. `DailyProgress` (AC5, AC18, unit part)
  - Do: write `test/features/habits/domain/daily_progress_test.dart` first: `state` and `remaining` for 0/5 (`notStarted`, 5), 2/5 (`inProgress`, 3), 5/5 (`complete`, 0), 0/0; `justCompleted` for (null → 3/3) false, (2/3 → 3/3) true, (3/4 → 3/3, a habit removed) false, (3/3 → 2/3) false, (3/3 → 3/3) false. Implement `lib/features/habits/domain/daily_progress.dart`.
  - Verify: `flutter test test/features/habits/domain/daily_progress_test.dart` passes.

- [x] T8. `TodayBoard` (AC3, AC6, domain part)
  - Do: write `test/features/habits/domain/today_board_test.dart` first: only habits in `sections.scheduled` get a `TodayHabit`, in the same order; `doneToday` reflects today's date in the completed set; each `streak` comes from `StreakCalculator` with the habit's own `isScheduledOn` and `startDate`; `progress` counts scheduled habits only (other-day and archived ignored); a habit with no check-ins gets streak 0. Implement `lib/features/habits/domain/today_board.dart` (`habits/domain` imports `streaks/domain` only).
  - Verify: `flutter test test/features/habits/domain/` passes; `rg "features/checkins" lib/features/habits/domain` finds nothing.

## Data

- [x] T9. `check_ins` table, schema v3 and migration (AC17, schema part)
  - Do: implement `lib/features/checkins/data/check_ins_table.dart` (columns, converters, FK and `@TableIndex.sql` partial unique index from plan.md). Register it in `AppDatabase`, bump `schemaVersion` to 3, add `PRAGMA foreign_keys = ON` in `beforeOpen`. Run build_runner, then `dart run drift_dev make-migrations`; wire `from2To3`. Confirm the partial index is in `drift_schema_v3.json` (if not, apply the plan's fallback: `customStatement` in `onCreate` and `from2To3` plus a `sqlite_master` test). Extend `test/core/db/migration_test.dart`: v1 → v3 and v2 → v3 `migrateAndValidate`; a v2 DB with a seeded habit keeps it and has an empty `check_ins`; on v3 a second live row for (habit, date) throws `SqliteException` while live + soft-deleted is accepted; `user_version` is 3. Update `app_database_test.dart` to expect `schemaVersion == 3`.
  - Verify: `flutter test test/core/db/` passes; the v3 schema dump, steps file and generated helpers are committed.

- [x] T10. `CheckInsDao` and `CheckInMapper`
  - Do: write `test/features/checkins/data/check_in_mapper_test.dart` first (row → `CheckIn`, UTC instants, `LocalDate`). Write `test/features/checkins/data/check_ins_dao_test.dart` (in-memory DB, habits seeded through `seedHabit`): `watchLive` excludes soft-deleted rows and emits after each write; `findLive` returns the live row or `null`; `findLatestDeleted` returns the most recent soft-deleted row by `deleted_at`; an insert for an unknown habit id fails (FK on). Implement `check_ins_dao.dart` and `check_in_mapper.dart`, register the DAO. Run build_runner.
  - Verify: `flutter test test/features/checkins/data/` passes.

- [x] T11. `DriftCheckInRepository` (AC2, AC17, data part)
  - Do: write `test/features/checkins/data/drift_check_in_repository_test.dart` first (`FakeClock`, real `UuidV7IdGenerator`): first `toggle` returns `true`, the id is UUIDv7, `created_at == updated_at`, `date` text is `yyyy-MM-dd`, `completed_at` is the clock instant in UTC; second `toggle` returns `false` and sets `deleted_at`; third returns `true`, the raw table still has **one** row for (habit, date) with `deleted_at` null, `updated_at` advanced and `completed_at` = time of the last check; toggles on two dates give two rows; `watchAll` emits after each toggle. Implement the repository with the toggle in one transaction. Add `test/helpers/check_in_fixtures.dart` (`seedCheckIn(db, habit, date)` through the repository).
  - Verify: `flutter test test/features/checkins/data/` passes.

## Application

- [x] T12. Check-in read providers
  - Do: write `test/features/checkins/application/check_ins_providers_test.dart` first (in-memory DB + `FakeClock`): `checkInsProvider` emits seeded check-ins and updates after a toggle; `completedDatesProvider` groups them by habit. Implement `check_in_repository_provider.dart` and `check_ins_providers.dart`. Run build_runner.
  - Verify: `flutter test test/features/checkins/application/` passes.

- [x] T13. `CheckInActions` (AC4, AC13, actions part)
  - Do: write `test/features/checkins/application/check_in_actions_test.dart` first: `toggleToday` uses `clock.today()` at call time (advance the `FakeClock` past midnight between two calls → rows on two dates); `toggle` inside the window writes; `toggle` outside it (today − 8, tomorrow, unscheduled day) throws `CheckInNotEditableException` and writes nothing. Implement `check_in_actions.dart` (keepAlive notifier). Run build_runner.
  - Verify: `flutter test test/features/checkins/application/` passes.

- [x] T14. `todayBoardProvider` (AC12, AC19, provider part)
  - Do: extend `test/features/habits/application/habits_providers_test.dart` first: the board lists scheduled habits with `doneToday` and streaks from seeded check-ins; a toggle emits a new board with progress +1; updating a habit's schedule through the repository emits the recomputed streak (AC12); a habit with 5 check-ins, archived, clock moved 2 scheduled days, restored → `streak 0, best 5` (AC19); crossing midnight emits a board for the new date with `doneToday` false. Add `todayBoardProvider` to `habits_providers.dart` (previous value kept while refreshing). Run build_runner.
  - Verify: `flutter test test/features/habits/application/` passes.

## Theme and strings (before presentation)

- [x] T15. Color tokens
  - Do: extend `test/app/theme/app_theme_test.dart` first: `HabloomColors` has `onPrimary`, `ringTrack`, `flameText`, `alertText`, `checkOutline` with the plan's values; `lerp`/`copyWith` include them; a contrast helper asserts the plan's pairs (`onPrimary` on `primary` ≥ 4.5, `flameText` on `surface` ≥ 4.5, `alertText` on `alertBackground` ≥ 4.5, `checkOutline` on `surface` ≥ 3, `onPrimary` on `ringTrack` ≥ 3). Implement in `app_colors.dart` and `habloom_colors.dart`.
  - Verify: `flutter test test/app/theme/` passes; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart'` finds nothing.

- [x] T16. ARB keys (AC20, keys part)
  - Do: add every key from the plan's l10n table to `lib/l10n/app_pt.arb` (with `@key` descriptions and typed placeholders) and `app_en.arb`; plurals use `=1` / `other`, never `one`. Run `flutter gen-l10n`. Extend `test/app/app_localization_test.dart` first: every plural key formatted at 0 where relevant, 1 and 3 in pt and en gives the plan's text (no "1 dias", no "0 dia", "seu 1 dia" / "seus 3 dias").
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/app/app_localization_test.dart test/tool/` passes.

## Presentation

- [x] T17. `ProgressRing` and `FlameIcon`
  - Do: write `test/core/widgets/progress_ring_test.dart` first: `paints..circle(track)..arc(...)` with sweep 2π·value for 0, 0.4, 1; with `MediaQuery(disableAnimations: true)` the final sweep is drawn on the first frame; the `center` child is shown. Write `test/core/widgets/flame_icon_test.dart`: paints a path with the `flame` fill; excluded from semantics. Implement `lib/core/widgets/progress_ring.dart` and `flame_icon.dart` (theme tokens only).
  - Verify: `flutter test test/core/widgets/` passes.

- [x] T18. `CheckToggle` (AC16, widget part)
  - Do: add `test/helpers/haptics.dart` (records `HapticFeedback.vibrate` calls on `SystemChannels.platform`). Write `test/features/habits/presentation/widgets/check_toggle_test.dart` first: size ≥ 48×48; unchecked → outline, no check icon; checked → check icon; `matchesSemantics(label: 'Marcar como feito: Ler', isButton: true, hasCheckedState: true, isChecked: false, hasTapAction: true)` and the checked variant with "Desmarcar: Ler"; a tap calls `onToggle` once and records one `lightImpact`; with `disableAnimations` the state changes on the first frame. Implement `widgets/check_toggle.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/check_toggle_test.dart` passes.

- [x] T19. `StreakLabel` and `AtRiskNotice` (AC14, AC15, widget part)
  - Do: write `test/features/habits/presentation/widgets/streak_label_test.dart` first: 0 → "Comece hoje sua sequência", no `FlameIcon`; 1 → "1 dia seguido" + flame; 12 → "12 dias seguidos" + flame. Write `at_risk_notice_test.dart`: 1 miss left, streak 2 → "Sequência em risco: faça hoje para não perder seus 2 dias."; 1 left, streak 1 → "… seu 1 dia."; 2 left, streak 21 → "Sequência em risco: você perdeu o último dia. Faça hoje para proteger seus 21 dias."; en-US forms for both. Implement `widgets/streak_label.dart` and `widgets/at_risk_notice.dart`.
  - Verify: `flutter test test/features/habits/presentation/widgets/` passes.

- [x] T20. `HabitCard` with toggle, streak and at-risk (AC3, AC16, card part)
  - Do: extend the widget tests first (`test/features/habits/presentation/widgets/habit_card_test.dart`): the card shows `StreakLabel`, `CheckToggle` and, only when `streak.atRisk`, `AtRiskNotice`; tapping the circle calls `onToggle` and does **not** call `onTap` (no route pushed); tapping the name area calls `onTap`; the card semantics node keeps "Mover para cima" / "Mover para baixo" and the toggle is a separate node. Change `widgets/habit_card.dart` to take a `TodayHabit` and `onToggle` with the split semantics from plan.md. Update spec 001 finders in `today_screen_test.dart`, `today_reorder_test.dart` and `accessibility_test.dart` that break because of the split.
  - Verify: `flutter test test/features/habits/presentation/` passes.

- [x] T21. Today wired to the board: toggle, ring, labels (AC1, AC2, AC3)
  - Do: extend `today_screen_test.dart` first: tap the circle of "Ler" → circle checked (semantics), a live row for (Ler, 2026-10-15), and "Comece hoje sua sequência" becomes "1 dia seguido" (AC1); tap again → unchecked, label back, raw row has `deleted_at`; tap again → checked and still one raw row (AC2); with one other-day and one archived habit and both sections expanded, `find.byType(CheckToggle)` only finds "Seus hábitos" cards and no "Marcar como feito: …" label exists for those two (AC3); the hint "Toque no círculo para marcar" is shown next to "Seus hábitos". Switch `today_screen.dart` to `todayBoardProvider`, pass `onToggle` → `checkInActions.toggleToday`, make `_droppedOrder` a `List<TodayHabit>`, add the hint. Existing reorder tests keep passing.
  - Verify: `flutter test test/features/habits/presentation/` passes.

- [x] T22. `DailyProgressCard` (AC5, AC6)
  - Do: write `test/features/habits/presentation/widgets/daily_progress_card_test.dart` first: 2/5 → "2/5", "Você está quase lá", "Faltam 3 hábitos para completar o dia."; 0/5 → "Um novo dia para crescer"; 4/5 → "Falta 1 hábito para completar o dia."; 5/5 → "Dia completo! Você ficou 1% melhor hoje." + "Cada dia completo faz seu jardim crescer."; semantics label "Progresso do dia: 2 de 5 hábitos feitos". Extend `today_screen_test.dart`: the card sits above "Seus hábitos" and reads "1/2" after one tap (AC1 ring part); no habits → no `DailyProgressCard`; only other-day habits ("Dia livre") → no card (AC6). Implement `widgets/daily_progress_card.dart` (without the celebration yet) and add it to Today.
  - Verify: `flutter test test/features/habits/presentation/` passes.

- [x] T23. Day-complete celebration (AC18)
  - Do: extend `today_screen_test.dart` first: 3 habits, 2 checked, tap the third → `DayCompleteCelebration` is found during the next ~1 s and gone after `pumpAndSettle`; uncheck + check → it plays again; pumping Today on a day already 3/3 → never found; with `MediaQuery(disableAnimations: true)` → never found and the haptic is still recorded. Implement `widgets/day_complete_celebration.dart` (`IgnorePointer`, `CustomPainter`, theme tokens) and the `didUpdateWidget` trigger in `DailyProgressCard` using `DailyProgress.justCompleted`.
  - Verify: `flutter test test/features/habits/presentation/` passes (run the celebration tests 5 times in a row to check they are not flaky).

- [x] T24. At-risk notice on Today (AC14, screen part)
  - Do: extend `today_screen_test.dart` first: a daily habit with check-ins on today − 3 and today − 2 and none yesterday → "Sequência em risco: faça hoje para não perder seus 2 dias."; a 21-day run then one miss → the "você perdeu o último dia … proteger seus 21 dias." variant; tapping the circle removes the notice and the label shows the new streak. Fix wiring if the test exposes gaps.
  - Verify: `flutter test test/features/habits/presentation/today_screen_test.dart` passes.

- [x] T25. Midnight rollover with check-ins (AC4)
  - Do: extend `today_screen_test.dart` first: `FakeClock` at 2026-10-15 23:59 with a checked daily habit; advance 2 min and `tester.pump(const Duration(minutes: 2))` → circle not checked, ring "0/1", the 2026-10-15 row still live; a tap creates the row for 2026-10-16. Fix wiring if the test exposes gaps.
  - Verify: `flutter test test/features/habits/presentation/today_screen_test.dart` passes.

- [x] T26. Accessibility guidelines (AC16, screen part)
  - Do: extend `test/features/habits/presentation/accessibility_test.dart` first: Today with checked and unchecked habits, an at-risk card and the progress card passes `meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline` and `textContrastGuideline`; the toggle announces checked state before and after a tap; the progress card announces "Progresso do dia: …"; the flame is not in the semantics tree; the spec 001 move up/down action tests still pass.
  - Verify: `flutter test test/features/habits/presentation/accessibility_test.dart` passes.

## l10n

- [x] T27. en-US copy and plurals (AC20)
  - Do: add en-US smoke tests to `today_screen_test.dart` with device locale `en_US`: "Your habits", "Tap the circle to check off", "Start your streak today", then after a tap "1 day in a row" and "Mark as done: Read" / "Unmark: Read", the progress headline and "1 habit left to complete the day.". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/ test/app/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features lib/core/widgets` finds no string literals.

## Manual check (in place of goldens / integration)

- [x] T28. Emulator check
  - Do: on an Android emulator (`flutter run`): check, uncheck and re-check; ring and streak label update with no visible lag (if there is lag, add the optimistic overlay from plan.md › Providers and state); light haptic on each tap; day-complete celebration plays once per transition and not with "Remove animations" on; tapping the circle never opens Edit, tapping the card does; drag reorder still works; TalkBack reads the toggle label and state and the progress card; layout against the **Hoje** artboard; no emoji anywhere.
  - Verify: findings noted in the PR description, and any fixes made with tests.

## Docs and final

- [x] T29. Docs
  - Do: `docs/architecture/data-model.md`: final `check_ins` columns, partial unique index, FK and `foreign_keys` pragma, "restore the soft-deleted row" re-check rule, daily progress living in `habits/domain` for now. `docs/architecture/overview.md`: data-flow example with the real provider names. `docs/design/design-system.md`: the new color tokens. `docs/adr/0006-…md`: "Resolved by spec 002" note under the open question. `docs/specs/README.md`: spec 002 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T30. Final: run `/verify 002`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and paste the output. Walk through AC1–AC20 against the tests above and the T28 emulator check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 002` report with real command outputs; every AC ticked.
