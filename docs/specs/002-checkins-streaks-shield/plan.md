# 002. Check-ins, streaks and shield: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

Two new feature folders from the [architecture overview](../../architecture/overview.md): `checkins/` (entity, table, repository, toggle use case, edit window) and `streaks/` (pure engine and shield policy, domain only). Today, which lives in `habits/`, combines them through a new pure `TodayBoard` and one provider. Everything stays reactive: a toggle writes to Drift, the `check_ins` watch stream emits, and the board, ring, streak labels and at-risk notices are recomputed. Nothing derived is stored ([ADR 0006](../../adr/0006-local-date-checkins-and-derived-streaks.md)).

Key decisions:

- **No cycles between features.** Dependencies run one way:
  - `streaks/domain` imports no feature code. The engine takes a start date, an `isScheduled(LocalDate)` predicate and a `Set<LocalDate>` of completed dates.
  - `checkins/domain` imports `habits/domain` (the edit window needs `Habit.isScheduledOn`).
  - `habits/domain` imports `streaks/domain` only. `TodayBoard` takes completed dates already grouped by habit id, not `CheckIn` objects.
  - `checkins/application` imports `habits/domain` only.
  - `habits/application` and `habits/presentation` import `checkins/application` (allowed by AGENTS.md rule 4).
- **The engine walks forward**, as the spec describes (start date → yesterday, then today if checked), in one pass that yields streak, best, misses in the current run, shield level, at-risk and misses left. ADR 0006 says "backwards", but the spec says both give the same result; walking forward is the only order that computes best streak in the same pass. The cost is O(days since start) per habit, so 20 habits × 3 years ≈ 22k steps on each check-in. That's negligible, so no cache.
- **Toggle = one repository transaction.** `toggle(habitId, date)` looks up the live row. If there is one, it soft-deletes it. If not, it restores the most recently soft-deleted row for (habit, date) (sets `deleted_at = null`, new `completed_at` and `updated_at`). If there is none, it inserts a new row. So a check → uncheck → check cycle reuses one row, and a partial unique index guarantees at most one live row per (habit, date) (AC2, AC17).
- **"Today" for the toggle is read at tap time** (`clock.today()` inside `CheckInActions.toggleToday`), not from the last value `todayProvider` emitted. The board itself is keyed on `todayProvider`, which re-emits at midnight (AC4).
- **Edit window in the domain.** `CheckInWindow.canEdit(habit, date, today)` = `today − 7 ≤ date ≤ today` and `habit.isScheduledOn(date)` (the latter already covers the start date). `CheckInActions.toggle(habit, date)` throws `CheckInNotEditableException` outside it. Today only calls `toggleToday`. Specs 003/004 reuse `toggle`.
- **Celebration trigger is a pure rule.** `DailyProgress.justCompleted(previous, next)` is true when `next` is complete and `next.done > previous.done`. A check-in that completes the day triggers it. Opening on an already complete day does not (there is no previous value), and neither does archiving or deleting the last unchecked habit (`done` does not grow). The progress card keeps the previous value in `didUpdateWidget`.
- **Card semantics are split in two nodes.** Today the whole `HabitCard` is one merged button. The check circle becomes its own semantics node (checked state + label). The rest of the card stays the merged "open edit" button with the move up/down custom actions. Otherwise the toggle would merge into the card and AC16 could not be announced.
- **No golden tests in this spec.** CI runs on Ubuntu and development is on Windows, so pixel goldens would not match across machines. The ring and flame painters are tested with the `paints` matcher (arc sweep, colors), which gives the same result on every OS. Goldens can come once there is a Linux golden workflow.

### Spec point to confirm

AC13 says "today and the 7 previous **scheduled** days", while *Rules › Editable days* says "today and the previous 7 days (today − 1 … today − 7), only on dates that are scheduled days". These differ for a Mon/Wed/Fri habit: 7 calendar days vs 7 occurrences (~2.5 weeks). This plan follows the Rules section (7 **calendar** days, scheduled ones only). AC13 was reworded to match (spec changelog, 2026-10-18).

## Data model changes

`schemaVersion` 2 → **3**. New table `check_ins`:

| Column | Drift type | SQL | Notes |
|---|---|---|---|
| `id` | `TextColumn` PK | TEXT | UUIDv7 from `IdGenerator` |
| `created_at` | `IntColumn` + `UtcMillisConverter` | INTEGER | |
| `updated_at` | `IntColumn` + `UtcMillisConverter` | INTEGER | set on every write (toggle, restore) |
| `deleted_at` | `IntColumn` nullable + converter | INTEGER NULL | un-check = soft delete |
| `habit_id` | `TextColumn` `references(Habits, #id)` | TEXT FK | habits are never hard-deleted, so the FK never blocks |
| `date` | `TextColumn` + `LocalDateConverter` | TEXT | `yyyy-MM-dd` |
| `completed_at` | `IntColumn` + `UtcMillisConverter` | INTEGER | UTC instant of the (latest) tap; audit only |

- Index: `@TableIndex.sql('CREATE UNIQUE INDEX check_ins_live_habit_date ON check_ins (habit_id, date) WHERE deleted_at IS NULL')`. It is a partial unique index, so soft-deleted rows do not collide with the live one, and its `habit_id` prefix also serves per-habit queries.
- `PRAGMA foreign_keys = ON` is set in `MigrationStrategy.beforeOpen`, so the FK is enforced. SQLite leaves it off by default. Existing `habits` rows are not affected.
- Migration: `from2To3: (m, schema) async { await m.createTable(schema.checkIns); await m.createIndex(schema.checkInsLiveHabitDate); }`, via `dart run drift_dev make-migrations`. It regenerates `app_database.steps.dart`, adds `drift_schemas/default/drift_schema_v3.json` and `test/core/db/generated/default/generated/schema_v3.dart`. All are committed.
- Migration test (`test/core/db/migration_test.dart`):
  - v1 → v3 and v2 → v3 `migrateAndValidate`.
  - A v2 database with a seeded habit (generated v2 data classes) keeps that habit after the upgrade and has an empty `check_ins` table.
  - On v3, a second live row for the same (habit, date) throws `SqliteException`, while a live row plus a soft-deleted row is accepted.
  - `user_version` is 3.
- Export format: no impact yet. These columns are the future `checkIns` export fields already sketched in the data model.
- `docs/architecture/data-model.md`: the final `check_ins` columns, the partial index, the FK and the `foreign_keys` pragma, and "restore the soft-deleted row" as the re-check rule.

## Files

| Layer | File | Change |
|---|---|---|
| streaks / domain | `lib/features/streaks/domain/shield.dart` | new: `enum ShieldLevel {sprouting, growing, formed}` with `size` (2/3/4) and `static ShieldLevel? forStreak(int streak)` (0 → null, 1–20, 21–65, 66+) |
| streaks / domain | `lib/features/streaks/domain/streak_calculator.dart` | new: `StreakStatus {streak, best, missesInRow}` (+ getters `shieldLevel`, `shieldSize` (0 when none), `atRisk`, `missesLeft` (`int?`, only when at risk)) and `StreakCalculator.compute({startDate, isScheduled, completedDates, today})` following the spec's algorithm. Check-ins after `today` or on unscheduled dates are ignored by construction (only scheduled days ≤ today are visited) |
| checkins / domain | `lib/features/checkins/domain/check_in.dart` | new: freezed `CheckIn {id, habitId, date, completedAt, createdAt, updatedAt}` |
| checkins / domain | `lib/features/checkins/domain/check_in_repository.dart` | new: `abstract interface class CheckInRepository`: `Stream<List<CheckIn>> watchAll()` (live rows of every habit), `Future<bool> toggle(String habitId, LocalDate date)` (returns the new state) |
| checkins / domain | `lib/features/checkins/domain/check_in_window.dart` | new: `CheckInWindow.days = 7`, `canEdit({required Habit habit, required LocalDate date, required LocalDate today})`, `CheckInNotEditableException` |
| checkins / domain | `lib/features/checkins/domain/completed_dates.dart` | new: `Map<String, Set<LocalDate>> completedDatesByHabit(Iterable<CheckIn>)` |
| checkins / data | `lib/features/checkins/data/check_ins_table.dart` | new: Drift `CheckIns` table (`@DataClassName('CheckInRow')`, columns and index above) |
| checkins / data | `lib/features/checkins/data/check_ins_dao.dart` | new: `CheckInsDao`: `watchLive()`, `findLive(habitId, date)`, `findLatestDeleted(habitId, date)`, `insertRow`, `updateRow(id, companion)` |
| checkins / data | `lib/features/checkins/data/check_in_mapper.dart` | new: `CheckInRow` → `CheckIn` |
| checkins / data | `lib/features/checkins/data/drift_check_in_repository.dart` | new: implements the interface; takes `CheckInsDao`, `Clock`, `IdGenerator`; `toggle` runs in one transaction as described in Approach |
| checkins / application | `lib/features/checkins/application/check_in_repository_provider.dart` | new: `checkInRepositoryProvider` |
| checkins / application | `lib/features/checkins/application/check_ins_providers.dart` | new: `checkInsProvider`, `completedDatesProvider` |
| checkins / application | `lib/features/checkins/application/check_in_actions.dart` | new: `CheckInActions` notifier: `toggleToday(Habit)`, `toggle(Habit, LocalDate)` |
| habits / domain | `lib/features/habits/domain/daily_progress.dart` | new: `DailyProgress {done, total}` + `remaining`, `state` (`enum DayProgressState {notStarted, inProgress, complete}`), `static bool justCompleted(DailyProgress? previous, DailyProgress next)`. The data model lists daily progress under `agenda/domain`; it starts here because Today owns it now, and spec 004 can move it. `data-model.md` is updated to say so |
| habits / domain | `lib/features/habits/domain/today_board.dart` | new: `TodayHabit {habit, doneToday, streak: StreakStatus}` and `TodayBoard {sections, scheduled: List<TodayHabit>, progress}`; `TodayBoard.from(TodaySections, Map<String, Set<LocalDate>> completedDates, LocalDate today)` |
| habits / application | `lib/features/habits/application/habits_providers.dart` | modify: add `todayBoardProvider` |
| core / widgets | `lib/core/widgets/progress_ring.dart` | new: `ProgressRing({value 0..1, size, strokeWidth, color, trackColor, center})`, a `CustomPainter`, with the sweep animated by `TweenAnimationBuilder` (zero duration when animations are disabled) |
| core / widgets | `lib/core/widgets/flame_icon.dart` | new: `FlameIcon(size)`, a `CustomPainter` of the design's flame path (fill `flame`, stroke `flameDeep`); decorative (`ExcludeSemantics`) |
| habits / presentation | `lib/features/habits/presentation/today_screen.dart` | modify: watch `todayBoardProvider` instead of `todaySectionsProvider`; progress card above "Seus hábitos" when `scheduled` is not empty; hint "Toque no círculo para marcar" in a row with the title; `_droppedOrder` becomes a `List<TodayHabit>` |
| habits / presentation | `lib/features/habits/presentation/widgets/daily_progress_card.dart` | new: stateful card (primary background, radius 24): 84 dp ring with "feitos/total", headline, subline, semantics label; runs the celebration when `DailyProgress.justCompleted(old, new)` |
| habits / presentation | `lib/features/habits/presentation/widgets/day_complete_celebration.dart` | new: ~1.2 s overlay (`IgnorePointer`, `CustomPainter`): petals in `logoPetal` / `logoCenter` burst out of the ring and fade, and the ring pulses once (scale 1 → 1.08 → 1). Not built when `MediaQuery.disableAnimationsOf` is true |
| habits / presentation | `lib/features/habits/presentation/widgets/check_toggle.dart` | new: 48×48 tap target with a 44 dp circle: `checkOutline` border when not done, filled `primary` with a white `LucideIcons.check` when done; `AnimatedContainer` (instant with reduce motion); `Semantics(button, checked, label)`; calls `HapticFeedback.lightImpact()` and then `onToggle` |
| habits / presentation | `lib/features/habits/presentation/widgets/streak_label.dart` | new: "Comece hoje sua sequência" (`textSecondary`, no flame) or `FlameIcon` + "N dias seguidos" (`flameText`) |
| habits / presentation | `lib/features/habits/presentation/widgets/at_risk_notice.dart` | new: `alertBackground` box, `alertText`, radius 12, chooses the copy by `missesLeft` |
| habits / presentation | `lib/features/habits/presentation/widgets/habit_card.dart` | modify: takes a `TodayHabit` and `onToggle`; layout `Column[Row[icon, name + StreakLabel, CheckToggle], if atRisk AtRiskNotice]`; the merged "open edit" semantics wrap the icon/name/streak area only, and the toggle is a separate node. `HabitSection` (Outros dias / Arquivados) is unchanged, so it has no toggle (AC3) |
| theme | `lib/app/theme/app_colors.dart`, `habloom_colors.dart` | new tokens (below) |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys (below); `lib/l10n/gen/*` regenerated |
| core / db | `lib/core/db/app_database.dart` | modify: add `CheckIns` / `CheckInsDao`, `schemaVersion => 3`, `from2To3`, `beforeOpen` foreign keys pragma |
| core / db | `lib/core/db/app_database.steps.dart`, `drift_schemas/default/drift_schema_v3.json`, `test/core/db/generated/**` | regenerated by `make-migrations` |
| docs | `docs/architecture/data-model.md`, `docs/architecture/overview.md`, `docs/design/design-system.md`, `docs/adr/0006-…md` | modify: `check_ins` final columns; data-flow example with the real provider names; the new color tokens; a "Resolved by spec 002" note under the ADR's open question (no change to the decision) |

### New color tokens

From the Hoje artboard. Contrast was computed for each pair (WCAG):

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `onPrimary` | `#FFFFFF` | ring arc, ring number, headline and subline on the progress card | 5.04 on `primary` |
| `ringTrack` | `#5A9A74` | ring track on the progress card | white arc on it: 3.33 (non-text, ≥ 3) |
| `flameText` | `#9A430B` | streak label "N dias seguidos" | 6.60 on `surface` (`flameDeep` is only 4.26, too low for 13 px) |
| `alertText` | `#8A3D0A` | at-risk notice text | 6.89 on `alertBackground` |
| `checkOutline` | `#948A79` | unchecked circle border | 3.40 on `surface`. The design's `#CFC6B5` is 1.69, below the 3:1 non-text minimum |

The design uses `#E3F0E6` for the subline, but that is 4.29 on `primary`, below 4.5 for 14 px text. The subline uses `onPrimary` instead.

## Providers and state

| Provider | Type | Exposes |
|---|---|---|
| `checkInRepositoryProvider` | `Provider<CheckInRepository>`, keepAlive | `DriftCheckInRepository(db.checkInsDao, clock, idGenerator)`; overridable in tests |
| `checkInsProvider` | `Stream<List<CheckIn>>` | `repository.watchAll()` |
| `completedDatesProvider` | `Future<Map<String, Set<LocalDate>>>` | `completedDatesByHabit(await checkInsProvider.future)` |
| `todayBoardProvider` | `Future<TodayBoard>` (same pattern as `todaySectionsProvider`: previous value kept while refreshing, no flicker) | `TodayBoard.from(await todaySectionsProvider.future, await completedDatesProvider.future, await todayProvider.future)` |
| `checkInActionsProvider` | `Notifier<void>`, keepAlive (like `habitActionsProvider`, so an await is not cut by disposal) | `toggleToday(Habit)` → `toggle(habit, clock.today())`; `toggle(Habit, LocalDate)` checks `CheckInWindow.canEdit` (throws `CheckInNotEditableException`), then calls `repository.toggle` |

`todaySectionsProvider` stays as it is (the board builds on it, and `reorderToday` already reads the repository directly).

Presentation state: `DailyProgressCard` keeps the last `DailyProgress` it was built with (to detect the transition) and the celebration `AnimationController`. The check circle has no local "optimistic" state. The Drift stream emits within the same frame batch as the write, which is enough for "at once" in AC1. If it lags on a device, an optimistic overlay in `TodayScreen` (like `_droppedOrder`) is the fallback.

## l10n keys

Every key gets an `@key` description in `app_pt.arb`. **Plurals use `=1` / `other`, never `one`**: in CLDR `pt`, `one` also covers 0, so `one` would produce "0 dia seguido".

| Key | pt-BR | en-US |
|---|---|---|
| `todayCheckHint` | Toque no círculo para marcar | Tap the circle to check off |
| `todayProgressValue(done, total)` | {done}/{total} | {done}/{total} |
| `todayProgressSemantics(done, total)` plural on `total` | =1: Progresso do dia: {done} de 1 hábito feito · other: Progresso do dia: {done} de {total} hábitos feitos | =1: Today's progress: {done} of 1 habit done · other: Today's progress: {done} of {total} habits done |
| `todayProgressHeadlineNotStarted` | Um novo dia para crescer | A new day to grow |
| `todayProgressHeadlineInProgress` | Você está quase lá | You're almost there |
| `todayProgressHeadlineComplete` | Dia completo! Você ficou 1% melhor hoje. | Day complete! You got 1% better today. |
| `todayProgressRemaining(count)` plural | =1: Falta 1 hábito para completar o dia. · other: Faltam {count} hábitos para completar o dia. | =1: 1 habit left to complete the day. · other: {count} habits left to complete the day. |
| `todayProgressCompleteBody` | Cada dia completo faz seu jardim crescer. | Every complete day makes your garden grow. |
| `habitCheckInMark(name)` | Marcar como feito: {name} | Mark as done: {name} |
| `habitCheckInUnmark(name)` | Desmarcar: {name} | Unmark: {name} |
| `habitStreakNone` | Comece hoje sua sequência | Start your streak today |
| `habitStreakDays(count)` plural | =1: 1 dia seguido · other: {count} dias seguidos | =1: 1 day in a row · other: {count} days in a row |
| `habitAtRiskLastChance(count)` plural | =1: Sequência em risco: faça hoje para não perder seu 1 dia. · other: Sequência em risco: faça hoje para não perder seus {count} dias. | =1: Streak at risk: do it today to keep your 1-day streak. · other: Streak at risk: do it today to keep your {count}-day streak. |
| `habitAtRiskProtect(count)` plural | =1: Sequência em risco: você perdeu o último dia. Faça hoje para proteger seu 1 dia. · other: … proteger seus {count} dias. | =1: Streak at risk: you missed the last day. Do it today to protect your 1-day streak. · other: … your {count}-day streak. |

The `=1` forms of the at-risk keys are an addition to the spec copy ("seus 1 dias" is wrong Portuguese). The spec's UX table gets the singular forms in the same changelog entry as the AC13 wording. The "proteger" variant only occurs from a streak of 21 on, since it needs a shield of at least 3, but it keeps the plural for safety.

## New dependencies

None. Haptics come from `flutter/services.dart` (`HapticFeedback`), reduce motion from `MediaQuery.disableAnimationsOf`, and the drawings use `CustomPainter`.

## Test plan

Helpers: `test/helpers/check_in_fixtures.dart` (`seedCheckIn(db, habit, date)` through the real repository); `test/helpers/streak_cases.dart`, a small DSL that turns `"d d m m d"` into completed dates and a daily schedule for the table tests; `test/helpers/haptics.dart` records `HapticFeedback.vibrate` calls on `SystemChannels.platform`.

| AC | Test type | Test file / what it checks |
|---|---|---|
| AC1 | widget | `today_screen_test.dart`: tap the circle of "Ler" → the circle is checked (semantics), `checkInRepository` has a live row for (Ler, 2026-10-15), the ring reads "1/2", and the label goes from "Comece hoje sua sequência" to "1 dia seguido" after `settle` |
| AC2 | widget + data | tap twice → not checked, ring and label back to the previous values; the raw `select(checkIns)` row has `deleted_at` set. Tap again → checked, and the raw table still has **one** row for (habit, date), with `deleted_at` null. `drift_check_in_repository_test.dart`: toggle × 3 → one row, `updated_at` advances, `completed_at` = the time of the last check |
| AC3 | widget | with one other-day and one archived habit, both sections expanded: `find.byType(CheckToggle)` only finds the cards in "Seus hábitos", and no "Marcar como feito: …" label exists for those two |
| AC4 | widget | `FakeClock` at 2026-10-15 23:59 with a checked daily habit → advance 2 min + `pump` → the circle is not checked, the ring reads "0/1", and the row for 2026-10-15 is still live. Then a tap creates the row for 2026-10-16. `check_in_actions_test.dart`: `toggleToday` uses `clock.today()` at call time |
| AC5 | unit + widget | `daily_progress_test.dart`: `state` and `remaining` for 0/5, 2/5, 5/5. Widget: 5 habits with 2 checked → "2/5", "Você está quase lá", "Faltam 3 hábitos para completar o dia."; 0 checked → "Um novo dia para crescer"; 5 checked → "Dia completo! Você ficou 1% melhor hoje." + "Cada dia completo faz seu jardim crescer."; 4/5 → "Falta 1 hábito …". Semantics label "Progresso do dia: 2 de 5 hábitos feitos" |
| AC6 | widget | no habits → no `DailyProgressCard` ("Nenhum hábito ainda"); only other-day habits → no card ("Dia livre") |
| AC7 | unit (table) | `test/features/streaks/domain/streak_calculator_test.dart`: `d d m` → 2 / at risk / 1 left; `d d m m` → 0 / not at risk; `d m d` → 2 / not at risk (today unchecked at the end of each case) |
| AC8 | unit (table) | `shield_test.dart`: `forStreak` for 0, 1, 20, 21, 65, 66, 400. Calculator: 20 × d then `m m` → 0; 21 × d then `m m` → 21 at risk, 1 left; `m m m` → 0; 65 × d + `m m m` → 0; 66 × d + `m m m` → 66 at risk, 1 left; + `m m m m` → 0 |
| AC9 | unit (table) | Mon/Wed/Fri predicate: a Tuesday and Thursday without check-ins are not misses; a check-in on a Tuesday adds nothing; days before `startDate` (with check-ins) are ignored; a check-in dated tomorrow adds nothing until `today` reaches it (the same case run with today + 1) |
| AC10 | unit | `d d` + today unchecked → 2, not at risk; `d d` + today checked → 3; `d m` + today checked → 2, not at risk (the check-in clears the risk) |
| AC11 | unit (table) | `d×5 m m d d` → streak 2, best 5; `d×3 m d×4` → streak 7, best 7; property-style loop over 200 seeded random sequences: `best ≥ streak` and `best ≥` every intermediate streak |
| AC12 | unit + application | calculator with the same completed dates under daily vs Mon/Wed/Fri predicates gives the expected different streaks. `habits_providers_test.dart`: update a habit's schedule through the repository → `todayBoardProvider` emits the recomputed streak |
| AC13 | unit (table) | `check_in_window_test.dart`: today ✓, today − 1 ✓, today − 7 ✓, today − 8 ✗, tomorrow ✗, a date before `startDate` ✗, an unscheduled weekday inside the window ✗, a scheduled weekday inside the window ✓. `check_in_actions_test.dart`: `toggle` outside the window throws `CheckInNotEditableException` and writes nothing |
| AC14 | widget | seed a daily habit with `d d` on the two days before yesterday and none yesterday → "Sequência em risco: faça hoje para não perder seus 2 dias."; a 21-day run plus one miss → the "você perdeu o último dia … proteger seus 21 dias." variant; tap the circle → the notice is gone. `at_risk_notice_test.dart`: `=1` forms in both locales |
| AC15 | widget | `streak_label_test.dart`: 0 → "Comece hoje sua sequência" and no `FlameIcon`; 1 → "1 dia seguido" + flame; 12 → "12 dias seguidos" + flame |
| AC16 | widget | `accessibility_test.dart`: `tester.getSize` of the toggle ≥ 48×48 and `meetsGuideline(androidTapTargetGuideline)` / `labeledTapTargetGuideline`; `matchesSemantics(label: 'Marcar como feito: Ler', isButton: true, hasCheckedState: true, isChecked: false)`, then after the tap `label: 'Desmarcar: Ler', isChecked: true`; the card node still has the move up/down actions (the existing spec 001 test passes) |
| AC17 | data | `migration_test.dart` (see Data model changes); `drift_check_in_repository_test.dart`: `id` is UUIDv7, `created_at == updated_at` on insert, the `date` text is `yyyy-MM-dd`, `completed_at` comes from the clock in UTC; `app_database_test.dart`: `schemaVersion == 3` |
| AC18 | unit + widget | `daily_progress_test.dart`: `justCompleted` for (null → 3/3) false, (2/3 → 3/3) true, (3/4 → 3/3, a habit removed) false, (3/3 → 2/3) false. Widget: 3 habits with 2 checked, tap the third → `DayCompleteCelebration` is found during the next ~1 s and gone after `pumpAndSettle`; uncheck + check → it plays again; pumping the app on a day already 3/3 → never found; with `MediaQuery(disableAnimations: true)` → never found, and the haptic is still recorded |
| AC19 | unit + application | calculator: `d×5` then `m m` (archived days) → streak 0, best 5. `habits_providers_test.dart`: habit with 5 check-ins, archived, `FakeClock` moved 2 scheduled days, restored → its `TodayHabit.streak` is `streak 0, best 5` |
| AC20 | unit + widget | the existing `check_arb_parity_test.dart` covers the new keys; `app_localization_test.dart` formats every plural key at 1 and 3 in pt and en (no "1 dias", no "0 dia"); en-US smoke test on Today ("Your habits", "Tap the circle to check off", "1 day in a row", "Mark as done: Read") |

Supporting tests:
- `check_in_mapper_test.dart`.
- `completed_dates_test.dart`.
- `today_board_test.dart`: only scheduled habits get a `TodayHabit`, and `progress` ignores other-day and archived habits.
- `progress_ring_test.dart` (`paints..arc(...)` sweep = 2π·value, track circle; with `disableAnimations` the final sweep is drawn on the first frame).
- `flame_icon_test.dart` (paints a path with the `flame` fill).
- Haptic test: each tap records one `HapticFeedbackType.lightImpact`.
- DST/month-boundary engine cases: a run across 2026-02-28 → 2026-03-01 and across a DST date (`LocalDate` arithmetic is UTC-based, so these act as regression guards).

## Implementation notes (deviations)

Recorded during `/implement 002` (2026-10-18):

- **Partial index:** `make-migrations` exported `@TableIndex.sql` into `drift_schema_v3.json` and the steps file, so the `customStatement` fallback was not needed.
- **`ProgressRing` at 0** draws only the track: a zero-length arc with a round cap would leave a dot at 12 o'clock. `progress_ring_test.dart` asserts "no arc" for 0 instead of a 0 sweep.
- **Card semantics:** the whole card keeps one `InkWell` (excluded from semantics) so any tap outside the circle opens Edit; the icon/name/streak area is its own merged button node (with the move actions and a 48 dp minimum height); `CheckToggle` is a sibling node; the at-risk notice is a plain text node below them. `HabitCard.habit` stays as a getter so spec 001 finders keep working.
- **Celebration trigger in tests:** `DailyProgressCard.debugCelebrationCount` (`@visibleForTesting`) counts started celebrations, so "never plays" can be asserted after `pumpAndSettle`. The ring pulse and the burst share one `AnimationController` in the card.
- **New tokens:** `AppRadius.notice` (12) for the at-risk notice. The progress card uses `AppSpacing.lg` (16) padding; the canvas has 20, which has no token.
- **Test helpers added:** `seedCheckIns` (in `check_in_fixtures.dart`), `pumpLocalized` (`pump_widget.dart`) for leaf widgets, and `reveal` / `revealAndTap` (`scrolling.dart`). The progress card pushes Today's sections below the 800×600 test viewport, so spec 001 tests that tap "Outros dias" / "Arquivados" now scroll first.

## Risks and mitigations

- **`@TableIndex.sql` with a partial index and `make-migrations`.** If drift_dev does not export the partial index into the schema dump, `validateDatabaseSchema` would flag a mismatch. Mitigation: confirm in the migration task. The fallback is to create the index with `customStatement` in both `onCreate` and `from2To3`, and assert it with a test query on `sqlite_master`.
- **Turning on `foreign_keys` may surface bad test data**, e.g. tests inserting check-ins for habit ids that don't exist. Mitigation: fixtures always seed through the repositories. Any failure this exposes is a real bug.
- **Nested gestures.** The card's `InkWell`, the delayed drag listener and the check button all share one area. A tap on the circle must not open Edit, and a long-press on the circle may still start a drag (acceptable). Mitigation: a widget test taps the circle and asserts that no route was pushed.
- **Semantics split may break spec 001's accessibility tests** that look up the card node. Mitigation: update those finders in the same task, and keep the custom actions on the card node.
- **"At once" on slow devices.** Recompute and DB round-trip happen on each tap. Mitigation: measure on the emulator during `/verify`. If there is visible lag, add the optimistic overlay described under Providers.
- **Copy accuracy with a shield of 4.** At a streak of 66 or more, two misses leave 2 more allowed, so the "proteger" variant shows "você perdeu o último dia" even though two days were missed. That follows the spec copy as written. Flagged for the product owner; no change in this plan.
- **Full-history recompute cost.** It is O(habits × days) on every emission, which is fine for years of data. If profiling ever shows otherwise, a rebuildable cache is allowed by overview rule 7 (no ADR needed).
