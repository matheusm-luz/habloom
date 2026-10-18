# 001. Habits and Today: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones). Work on branch `spec/001-habits-and-today`.

Order note: the usual order is domain → data → application → presentation → l10n → goldens/integration. Two things move earlier. The theme tokens (T19) and the ARB keys (T20) come before presentation, because AGENTS.md rules 9 and 10 forbid string literals and raw colors in widgets. The l10n task near the end (T29) is the en-US check. This spec has no goldens or integration tests (see the plan's test plan). Their place is taken by the accessibility guideline tests and the manual emulator check (T30).

## Domain (pure Dart, test first)

- [x] T1. `clockTicks`, `nextLocalMidnight` and `FakeClock` (AC7, unit part)
  - Do: add `test/helpers/fake_clock.dart` (`FakeClock(DateTime)` implementing `Clock`, with `advance(Duration)` and `set(DateTime)`). Write `test/core/time/clock_ticker_test.dart` first (`fakeAsync`): emits `now` at once; emits again at the next boundary; `nextLocalMidnight` at 23:59, at 00:00 exactly, across month end (10-31), year end (12-31) and a DST-change day. Watch it fail. Implement `lib/core/time/clock_ticker.dart` (`dart:async` only).
  - Verify: `flutter test test/core/time/clock_ticker_test.dart` passes; `clock_ticker.dart` imports only `dart:*` and `core/time/`.

- [x] T2. `HabitIcon` and `HabitAccent` enums
  - Do: write `test/features/habits/domain/habit_icon_test.dart` first: 24 values; keys unique and equal to the plan's icon table in order; each icon's accent matches the table; `fromKey` round-trips every key; an unknown key returns `null`; `HabitIcon.defaultIcon == HabitIcon.walk`. Implement `lib/features/habits/domain/habit_icon.dart`.
  - Verify: `flutter test test/features/habits/domain/habit_icon_test.dart` passes.

- [x] T3. `Schedule` sealed type (AC4, unit part)
  - Do: write `test/features/habits/domain/schedule_test.dart` first: `fromWeekdays({})` throws `ArgumentError`; 7 days → `DailySchedule`; 1–6 days → `WeekdaysSchedule`; out-of-range weekday throws; `includes` per ISO weekday; `weekdays` sorted Monday first; `toMask()` / `fromMask()` round-trip for every single day, Mon/Wed/Fri (= 21) and 127 (→ daily); `fromMask(0)` and `fromMask(128)` throw; equality. Implement `lib/features/habits/domain/schedule.dart`.
  - Verify: `flutter test test/features/habits/domain/schedule_test.dart` passes.

- [x] T4. `HabitName` and `Habit` model (AC3, AC6, unit part)
  - Do: write `test/features/habits/domain/habit_name_test.dart` first (trim; blank and only-spaces are invalid; 1 char, 60 chars valid; 61 invalid; surrounding spaces don't count toward the limit) and `test/features/habits/domain/habit_test.dart` (`isArchived`; `isScheduledOn` is false before `startDate`, true on it, and follows the schedule's weekdays). Implement `habit_name.dart` and freezed `habit.dart`. Run build_runner.
  - Verify: `flutter test test/features/habits/domain/` passes.

- [x] T5. `HabitDraft` (AC3, AC4, unit part)
  - Do: write `test/features/habits/domain/habit_draft_test.dart` first: `initial()` has empty name, default icon, daily mode, all 7 weekdays; `fromHabit` for daily and weekday habits; `nameIsValid` uses `HabitName`; `weekdaysAreValid` is false only in specific mode with 0 days; `isValid`; `toSchedule()` gives `DailySchedule` for daily mode or for specific mode with all 7 days. Implement `lib/features/habits/domain/habit_draft.dart`. Run build_runner.
  - Verify: `flutter test test/features/habits/domain/habit_draft_test.dart` passes.

- [x] T6. `TodaySections` (AC5, AC6, AC12, unit part)
  - Do: write `test/features/habits/domain/today_sections_test.dart` first (table-driven): Mon/Wed/Fri habit on Tue 2026-10-13 → `otherDays`, on Wed 2026-10-14 → `scheduled`; today before `startDate` → `otherDays`; archived → `archived` only, whatever its schedule; input order is kept inside each section; empty input → three empty lists. Implement `lib/features/habits/domain/today_sections.dart`.
  - Verify: `flutter test test/features/habits/domain/today_sections_test.dart` passes.

- [x] T7. `reorderWithinVisible` (AC14, AC15, unit part)
  - Do: write `test/features/habits/domain/reorder_test.dart` first (table-driven): A,B,C all visible, move C(2) → 0 → C,A,B; full order A,X,B with X hidden: B above A → B,A,X; A below B → X,B,A; move to the end of visible; same index → unchanged; several hidden habits (other-day and archived) keep their relative order in every case; result is a permutation of `fullOrder`. Use the same `to` index convention as `SliverReorderableList.onReorder` (document it in the function's doc comment). Implement `lib/features/habits/domain/reorder.dart`.
  - Verify: `flutter test test/features/habits/domain/reorder_test.dart` passes.

- [x] T8. `DayPart` (AC18, unit part)
  - Do: write `test/features/habits/domain/day_part_test.dart` first (table-driven): 04:59 → evening, 05:00 → morning, 11:59 → morning, 12:00 → afternoon, 17:59 → afternoon, 18:00 → evening, 00:00 → evening; `nextDayPartBoundary` from each range gives 05:00 / 12:00 / 18:00 / next 00:00 (including from 23:59 and across month end). Implement `lib/features/habits/domain/day_part.dart`.
  - Verify: `flutter test test/features/habits/domain/day_part_test.dart` passes.

- [x] T9. `HabitRepository` interface
  - Do: add `lib/features/habits/domain/habit_repository.dart` with the methods listed in plan.md (doc comment on each: what "all" means, that `softDelete` sets `deleted_at`, that `saveOrder` takes every non-deleted id).
  - Verify: `flutter analyze` reports 0 issues; `rg "package:(flutter|drift|riverpod|flutter_riverpod)|/data/" lib/features/habits/domain` finds nothing.

## Data

- [x] T10. Drift type converters
  - Do: write `test/core/db/converters_test.dart` first: `UtcMillisConverter` round-trip, a local `DateTime` is stored as UTC millis and read back as UTC with the same instant, millisecond precision kept; `LocalDateConverter` round-trip and `yyyy-MM-dd` format (zero padded). Implement `lib/core/db/converters.dart`.
  - Verify: `flutter test test/core/db/converters_test.dart` passes.

- [x] T11. `habits` table, schema v2 and migration (AC16)
  - Do: implement `lib/features/habits/data/habits_table.dart` (columns, converters and `CHECK` from plan.md). Register it in `AppDatabase`, bump `schemaVersion` to 2. Run build_runner, then `dart run drift_dev make-migrations` to write `drift_schemas/default/drift_schema_v2.json`, `lib/core/db/app_database.steps.dart` and `test/core/db/generated/`. Wire `MigrationStrategy` with `stepByStep(from1To2: …)`. Write `test/core/db/migration_test.dart` (`SchemaVerifier` v1 → v2 + `validateDatabaseSchema()`; a v1 DB opened by the v2 app has an empty `habits` table). Update `app_database_test.dart` to expect `schemaVersion == 2`.
  - Verify: `flutter test test/core/db/` passes; the v2 schema dump, steps file and generated helpers are committed.

- [x] T12. `HabitsDao` and `HabitMapper`
  - Do: write `test/features/habits/data/habit_mapper_test.dart` first (row ↔ `Habit` for daily and weekday schedules, archived and not; unknown `icon_key` → default icon). Write `test/features/habits/data/habits_dao_test.dart` (in-memory DB): `watchAll` excludes `deleted_at` rows and is ordered by `sort_order`; `watchById` emits `null` for a deleted row; `maxSortOrder` is `null`/`-1` on an empty table; `setSortOrders` updates all rows in one transaction. Implement `habits_dao.dart` and `habit_mapper.dart`, register the DAO in `AppDatabase`. Run build_runner.
  - Verify: `flutter test test/features/habits/data/` passes.

- [x] T13. `DriftHabitRepository`: create, update, watch (AC2, AC16, data part)
  - Do: write `test/features/habits/data/drift_habit_repository_test.dart` first, with `FakeClock` and the real `UuidV7IdGenerator`: `create` gives a UUIDv7 id (version nibble 7), `created_at == updated_at`, `deleted_at` and `archived_at` null, `sort_order = max + 1` (0 on an empty table); `update` changes name/icon/schedule and advances `updated_at` but keeps `start_date`, `created_at`, `sort_order`; `watchAll` emits after each write; a 61-char name is rejected. Implement `create`, `update`, `watchAll`, `watchById` in `drift_habit_repository.dart`. Add `test/helpers/habit_fixtures.dart` (`seedHabit(db, …)` through the repository with a pinned clock).
  - Verify: `flutter test test/features/habits/data/drift_habit_repository_test.dart` passes.

- [x] T14. `DriftHabitRepository`: archive, restore, soft delete, save order (AC10, AC11, AC14, data part)
  - Do: extend the repository test first: `archive` sets `archived_at` and `updated_at`, keeps `start_date` and `sort_order`; `restore` clears `archived_at` with the same `start_date` and `sort_order`; `softDelete` sets `deleted_at`, a raw `select(habits)` still returns the row, `watchAll` and `watchById` exclude it; `saveOrder([…])` writes `sort_order = index` for every id and bumps `updated_at`. Implement the methods. Add `createFileTestDatabase(File)` to `test/helpers/test_database.dart` and a test that the order survives closing and reopening a file DB.
  - Verify: `flutter test test/features/habits/data/` passes.

## Application

- [x] T15. `todayProvider` (AC7, provider part)
  - Do: write `test/core/time/today_provider_test.dart` first (`ProviderContainer` + `FakeClock` + `fakeAsync`): first value is `clock.today()`; after advancing past midnight a new date is emitted; equal dates are not re-emitted; a simulated `AppLifecycleState.resumed` re-reads the clock (via `TestWidgetsFlutterBinding` lifecycle, or a widget test if the listener needs a binding). Implement `lib/core/time/today_provider.dart` (keepAlive, `clockTicks` + `nextLocalMidnight`, `AppLifecycleListener` disposed on `ref.onDispose`). Extend `pumpHabloomApp` with an optional `Clock clock` parameter. Run build_runner.
  - Verify: `flutter test test/core/time/` passes.

- [x] T16. Habit read providers
  - Do: write `test/features/habits/application/habits_providers_test.dart` first (in-memory DB + `FakeClock`): `habitsProvider` emits seeded habits in order and updates after a write; `todaySectionsProvider` splits them for today and re-evaluates when the clock crosses midnight; `dayPartProvider` changes at 12:00; `habitProvider(id)` emits the habit, then `null` after soft delete. Implement `habit_repository_provider.dart` and `habits_providers.dart`. Run build_runner.
  - Verify: `flutter test test/features/habits/application/habits_providers_test.dart` passes.

- [x] T17. `HabitEditorController` (AC3, AC4, AC6, controller part)
  - Do: write `test/features/habits/application/habit_editor_controller_test.dart` first: new controller starts from `HabitDraft.initial()`, `isNew`, not dirty, `canSave` false; `setName` marks `nameTouched`, `showNameError` true only when touched and blank after trim; `setSpecific` keeps the current selection (7 from daily); `toggleWeekday` in daily mode switches to specific with that day off; 0 days → `showWeekdaysError`, `canSave` false; `isDirty` compares draft with initial (and is false again after reverting a change); `save()` on new with `FixedClock(2026-10-15)` creates with `startDate == 2026-10-15` and a trimmed name; all 7 days saves `DailySchedule`; edit controller loads from `habitProvider(id)`, `isArchived` reflects the habit, `save()` calls `update`. Implement `habit_editor_controller.dart`. Run build_runner.
  - Verify: `flutter test test/features/habits/application/habit_editor_controller_test.dart` passes.

- [x] T18. `HabitActions` (AC10, AC11, AC15, actions part)
  - Do: write `test/features/habits/application/habit_actions_test.dart` first: `archive` / `restore` / `delete` call through to the repository and the sections update; `reorderToday(from, to)` with full order A,X,B (X on another weekday) and B moved above A persists B,A,X, X keeps its relative order. Implement `habit_actions.dart`. Run build_runner.
  - Verify: `flutter test test/features/habits/application/` passes.

## Theme and strings (before presentation)

- [x] T19. Theme tokens and `HabitAccentColors`
  - Do: extend `test/app/theme/app_theme_test.dart` first: the new `HabloomColors` tokens (`surface`, `outline`, `outlineStrong`, `surfaceMuted`, `logoPetal`, `logoCenter`) exist with the plan's values; `HabitAccentColors` is registered and every `HabitAccent` resolves to the plan's foreground/tint pair; `lerp`/`copyWith` behave; FAB, filled button, input, segmented button, snackbar and card themes are set. Implement the changes in `app_colors.dart`, `habloom_colors.dart`, new `habit_accent_colors.dart` and `app_theme.dart`.
  - Verify: `flutter test test/app/theme/` passes; `rg "0x[0-9A-Fa-f]{8}|Color\(0x" lib --glob '!lib/app/theme/app_colors.dart'` finds nothing.

- [x] T20. ARB keys and `habit_icon_visuals.dart` (AC17, keys part)
  - Do: add every key from the plan's l10n table to `lib/l10n/app_pt.arb` (with `@key` descriptions and typed placeholders) and `app_en.arb`, including the `weekdayLong/Short/Letter` and `habitIconLabel` selects. Run `flutter gen-l10n`. Write `test/features/habits/presentation/habit_icon_visuals_test.dart` first: every `HabitIcon` maps to an `IconData` and to a non-empty label in pt and en (no fallback `other` text); `scheduleSummary` gives "Todos os dias" for daily and "Seg, Qua, Sex" / "Mon, Wed, Fri" for Mon/Wed/Fri. Implement `lib/features/habits/presentation/habit_icon_visuals.dart`.
  - Verify: `flutter gen-l10n` exits 0; `dart run tool/check_arb_parity.dart` exits 0; `flutter test test/features/habits/presentation/habit_icon_visuals_test.dart test/tool/` passes.

## Presentation

- [x] T21. Header widgets: logo, date, greeting (AC18 and AC7, widget part)
  - Do: write `test/features/habits/presentation/widgets/today_header_test.dart` first: at 2026-10-15 09:00 shows "Quinta, 15 de outubro" and "Bom dia"; with a `FakeClock` advanced past 18:00 + `tester.pump(…)` shows "Boa noite"; the logo has a semantic label "Habloom". Implement `lib/core/widgets/habloom_logo.dart` (`CustomPainter`, theme tokens only), `widgets/today_header.dart` and `widgets/habit_icon_tile.dart` (44×44, accent foreground on tint, `muted` variant).
  - Verify: `flutter test test/features/habits/presentation/widgets/` passes.

- [x] T22. Today screen: list, empty states, FAB (AC1 display, AC5, AC12)
  - Do: write `test/features/habits/presentation/today_screen_test.dart` first: empty DB → "Nenhum hábito ainda", body and "Criar hábito"; seeded habits scheduled today appear under "Seus hábitos" in order with icon tile and name; Mon/Wed/Fri habit with clock on Tuesday is not listed, on Wednesday it is; active habits but none today → "Dia livre" / "Nenhum hábito programado para hoje."; footer text shown; FAB has the "Adicionar novo hábito" label; no `CircularProgressIndicator` on first frame. Replace the placeholder `today_screen.dart` with the `CustomScrollView` layout; add `widgets/habit_card.dart` (display only for now) and `widgets/today_empty_state.dart`.
  - Verify: `flutter test test/features/habits/presentation/today_screen_test.dart` passes.

- [x] T23. Collapsible "Outros dias" and "Arquivados" sections (AC13 display, AC12)
  - Do: extend `today_screen_test.dart` first: with 2 other-day and 1 archived habit, headers "Outros dias (2)" and "Arquivados (1)"; rows hidden until the header is tapped and hidden again on a second tap; other-day rows show "Seg, Qua, Sex"; archived rows use the muted tile; each section absent when empty; "Arquivados" still shows under the "Nenhum hábito ainda" empty state; "Outros dias" shows under "Dia livre". Implement `widgets/habit_section.dart` and wire it into Today.
  - Verify: `flutter test test/features/habits/presentation/today_screen_test.dart` passes.

- [x] T24. Routes and New habit form (AC1 navigation, AC2, AC3, AC4)
  - Do: write `test/features/habits/presentation/habit_form_screen_test.dart` first: "Criar hábito" on the empty state and the FAB open "Novo hábito" over the bottom bar; fresh form has the button disabled and no name error; "   " keeps it disabled; after editing to blank, "Dê um nome ao seu hábito." shows; "  Ler  " saves as "Ler" (read back from the repository); 70 typed chars leave 60; counter hidden at 49 chars and shows "50/60" at 50; "Dias específicos" + all days off → "Escolha pelo menos um dia." and button disabled; all 7 selected → saved row has `schedule_type = 'daily'`, `weekdays_mask = 127`; with two seeded habits, a new one appears **last** in "Seus hábitos" and the form closes. Add `rootNavigatorKey`, `/today/habits/new`, `/today/habits/:habitId/edit` and `AppRoutes` helpers to `router.dart`. Implement `habit_form_screen.dart` (new mode), `widgets/habit_icon_picker.dart` and `widgets/frequency_picker.dart`, and the info card. Run build_runner.
  - Verify: `flutter test test/features/habits/presentation/habit_form_screen_test.dart` passes.

- [x] T25. Edit habit and discard guard (AC8, AC9, AC13 navigation)
  - Do: extend `habit_form_screen_test.dart` first: tapping a card opens "Editar hábito" prefilled; changing name, icon and frequency then "Salvar" updates Today; a frequency that excludes today moves it to "Outros dias"; tapping an other-day row opens Edit with "Arquivar hábito", an archived row opens Edit with "Restaurar hábito"; edit name → close → "Descartar alterações?"; "Cancelar" stays, "Descartar" closes; same with `tester.binding.handlePopRoute()`; with no changes, close and back pop immediately. Make cards and section rows tappable; add edit mode, the `PopScope` guard and the discard dialog.
  - Verify: `flutter test test/features/habits/presentation/habit_form_screen_test.dart` passes.

- [x] T26. Archive, restore, delete (AC10, AC11)
  - Do: extend `habit_form_screen_test.dart` first: "Arquivar hábito" returns to Today, card gone, snackbar "Hábito arquivado" with "Desfazer"; "Desfazer" brings the card back in the same position; restore through "Arquivados" → Edit → "Restaurar hábito" returns it to Today with its original start date; "Excluir hábito" → "Excluir hábito?" dialog; "Cancelar" keeps it; "Excluir" removes it from Today and both sections, and the raw row has `deleted_at` set. Implement the actions in the form, the delete dialog, and the snackbar on Today (shown through the root `ScaffoldMessenger`).
  - Verify: `flutter test test/features/habits/presentation/habit_form_screen_test.dart` passes.

- [x] T27. Midnight rollover on Today (AC7, widget part)
  - Do: write the test first in `today_screen_test.dart`: `FakeClock` at 2026-10-15 23:59 (Thursday), a Thu-only and a Fri-only habit; advance the clock 1 minute and `tester.pump(const Duration(minutes: 1))` → header shows "Sexta, 16 de outubro" and only the Fri habit is under "Seus hábitos"; no restart. Fix wiring if the test exposes gaps (header and sections must both read `todayProvider`).
  - Verify: `flutter test test/features/habits/presentation/today_screen_test.dart` passes.

- [x] T28. Drag to reorder and accessibility actions (AC14, AC15, widget part)
  - Do: write the tests first in `test/features/habits/presentation/today_reorder_test.dart`: A,B,C today; long-press C (`startGesture`, `pump(kLongPressTimeout)`, `moveBy`, `up`) and drop above A → C,A,B; restart with a file-backed DB (dispose via `pumpWidget(SizedBox())`, reopen a new `AppDatabase` on the same file, re-pump) → still C,A,B; "Mover para cima" on C twice via `SemanticsOwner.performAction` → C,A,B, "Mover para baixo" reverses it; first card has no "Mover para cima", last has no "Mover para baixo"; rows in "Outros dias" / "Arquivados" don't start a drag; with hidden X between A and B, reordering A and B keeps X's relative place in the DB. Implement `SliverReorderableList` with `ReorderableDelayedDragStartListener` in `habit_card.dart`, the local list copy for drag feedback, and the custom semantics actions calling `reorderToday`.
  - Verify: `flutter test test/features/habits/presentation/today_reorder_test.dart` passes (run it 5 times in a row to check it is not flaky).

## l10n

- [x] T29. en-US copy (AC17)
  - Do: add en-US smoke tests to `today_screen_test.dart` and `habit_form_screen_test.dart` with device locale `en_US`: "Good morning", "Thursday, October 15", "Your habits", "No habits yet", "New habit", "Create habit", icon button label "Walking", weekday label "Monday". Review the en copy against the plan's table.
  - Verify: `flutter test test/features/habits/presentation/` passes; `dart run tool/check_arb_parity.dart` exits 0; `rg "Text\('|Text\(\"" lib/features/habits` finds no string literals.

## Accessibility and manual check (in place of goldens / integration)

- [x] T30. Tap targets and labels, emulator check
  - Do: write `test/features/habits/presentation/accessibility_test.dart`: Today (with habits and sections expanded) and the form pass `meetsGuideline(androidTapTargetGuideline)` and `meetsGuideline(labeledTapTargetGuideline)`; every icon button has its l10n name and selected state; weekday buttons are named "Segunda" … "Domingo"; the close button is "Fechar". Then on an Android emulator (`flutter run`): create, edit, archive/undo, restore, delete, drag reorder, TalkBack move actions, layout against the **Hoje** and **Novo hábito** artboards, and no emoji anywhere.
  - Verify: `flutter test test/features/habits/presentation/accessibility_test.dart` passes; emulator findings noted in the PR description, and any fixes made.

## Docs and final

- [x] T31. Docs
  - Do: `docs/architecture/data-model.md`: final `habits` columns, millis timestamps, `color_key` / `reminder_time` not added yet. `docs/design/design-system.md`: new color tokens and the accent palette. `docs/architecture/overview.md`: `todayProvider` and the `core/db` exception for feature tables. `docs/specs/README.md`: spec 001 status → In progress. Update `plan.md` where the implementation deviated.
  - Verify: links resolve (open each changed doc); docs describe what the code actually does.

- [x] T32. Final: run `/verify 001`, check all acceptance criteria in spec.md, update docs and statuses.
  - Do: run the full quality gate plus `dart run build_runner build -d && flutter gen-l10n && git diff --exit-code` (generated code up to date) and paste the output. Walk through AC1–AC18 against the tests above and the T30 emulator check. Tick the ACs in spec.md and set spec and index status to Done.
  - Verify: `/verify 001` report with real command outputs; every AC ticked.
