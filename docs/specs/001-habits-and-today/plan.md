# 001. Habits and Today: plan

- **Spec:** [spec.md](spec.md)
- **Status:** Approved

## Approach

Build the first real feature slice in `lib/features/habits/`, in the usual order: pure-Dart domain (habit, schedule, icon set, "scheduled today", reorder), a Drift `habits` table with a v1 → v2 migration, a repository, Riverpod providers, then the Today screen and the New/Edit habit form. Everything reactive comes from Drift `watch` streams, so a save, archive or reorder shows on Today without manual refreshes.

Key decisions:

- **"Today" is a stream, not a getter.** A new `todayProvider` (in `core/time/`) emits `clock.today()` and re-emits at the next local midnight via a `Timer`, plus on app resume. This is what makes AC7 work without a restart. The greeting uses the same mechanism with boundaries at 05:00, 12:00 and 18:00. Tests drive it with a controllable `FakeClock` and `tester.pump(duration)`.
- **Schedule is a sealed type** (`DailySchedule` / `WeekdaysSchedule`). Its constructor normalizes 7 weekdays into `daily` and rejects an empty set, so AC4's "all 7 → daily" rule holds in one place. In the DB it maps to `schedule_type` + `weekdays_mask` (Mon=1 … Sun=64, 127 for daily), as in the [data model](../../architecture/data-model.md).
- **The icon set is a domain enum** (`HabitIcon`, 24 values, stable `key` stored in `icon_key`), and each icon has a fixed `HabitAccent`. The presentation layer maps icon → Lucide `IconData` and l10n label, and accent → theme colors. This keeps the domain free of Flutter and the colors in theme tokens.
- **One global order.** `sort_order` covers all non-deleted habits (active and archived). Reordering on Today runs a pure function, `reorderWithinVisible(fullOrder, visibleOrder, from, to)`, which moves the habit right above the visible habit it was dropped on (or right below the last one when dropped at the end). Hidden habits keep their relative order (AC15). The repository then rewrites `sort_order = index` for every habit in one transaction. The list is small, so this is cheaper than gap-based ordering and has no edge cases.
- **Form = one screen for New and Edit**, at the root navigator (covers the bottom bar), with a family notifier that holds a draft and the initial draft. "Dirty" means `draft != initial`, and that drives the discard dialog through `PopScope`.
- **Spec ambiguity, resolved like this (confirmed by the product owner on 2026-10-17):**
  - The save button is disabled while the form is invalid, so "error when empty on save attempt" becomes: the name error shows once the field has been edited and is blank after trimming. On a fresh New habit form, the button is just disabled, with no error.
  - Switching "Todos os dias" → "Dias específicos" keeps the current selection (all 7 when coming from daily). Tapping a weekday while in daily mode switches to specific mode with that day turned off (same as the prototype). With 0 days, "Escolha pelo menos um dia." shows.
  - Archive and Restore close the form and return to Today. The form pops with a result (`HabitFormResult.archived`); Today, which pushed it, shows the "Hábito arquivado" notice in its own `ScaffoldMessenger`, so the floating `SnackBar` is laid out above Today's FAB. It has `duration: 3s`, `persist: MediaQuery.accessibleNavigationOf(context)` (Flutter persists snackbars with an action by default; we keep it only for screen reader users), `showCloseIcon: true`, and "Desfazer" restores the habit. (Changed 2026-10-18, see spec changelog.)
  - The character counter shows from 50 characters on ("50/60").

## Data model changes

`schemaVersion` 1 → **2**. New table `habits`:

| Column | Drift type | SQL | Notes |
|---|---|---|---|
| `id` | `TextColumn` PK | TEXT | UUIDv7 from `IdGenerator` |
| `created_at` | `IntColumn` + `UtcMillisConverter` | INTEGER | UTC epoch millis |
| `updated_at` | `IntColumn` + `UtcMillisConverter` | INTEGER | set on every write |
| `deleted_at` | `IntColumn` nullable + converter | INTEGER NULL | soft delete |
| `name` | `TextColumn` `withLength(min: 1, max: 60)` | TEXT | trimmed by the domain before writing |
| `icon_key` | `TextColumn` | TEXT | `HabitIcon.key` |
| `schedule_type` | `TextColumn` | TEXT | `daily` \| `weekdays` |
| `weekdays_mask` | `IntColumn`, `CHECK (weekdays_mask BETWEEN 1 AND 127)` | INTEGER | 127 for daily |
| `start_date` | `TextColumn` + `LocalDateConverter` | TEXT | `yyyy-MM-dd` |
| `sort_order` | `IntColumn` | INTEGER | global order |
| `archived_at` | `IntColumn` nullable + converter | INTEGER NULL | |

- **Not added yet:** `color_key` (the color comes from the icon, per spec OQ3) and `reminder_time` (comes with spec 006, in its own migration). `docs/architecture/data-model.md` is updated to say so.
- Timestamps use `IntColumn` with a `TypeConverter<DateTime, int>` instead of `DateTimeColumn`, because Drift's default stores **seconds**, while the data model says millis.
- Migration: `MigrationStrategy(onCreate: m.createAll, onUpgrade: stepByStep(from1To2: (m, schema) => m.createTable(schema.habits)))`, using the step helpers that `dart run drift_dev make-migrations` generates (`lib/core/db/app_database.steps.dart`). The v2 dump (`drift_schemas/default/drift_schema_v2.json`) and the generated test helpers (`test/core/db/generated/`) are committed.
- Migration test: `test/core/db/migration_test.dart` uses `SchemaVerifier` to migrate v1 → v2 and validate it, and to check that a v1 database opened by the v2 app has an empty `habits` table.
- Export format: no impact yet (backup is spec 010+). The `habits` columns are the future export fields.

## Files

| Layer | File | Change |
|---|---|---|
| core | `lib/core/time/clock_ticker.dart` | new: `Stream<DateTime> clockTicks(Clock, DateTime Function(DateTime now) nextBoundary)`. Emits `now` at once, then at each boundary. Also `nextLocalMidnight(DateTime)`. Pure Dart (`dart:async`) |
| core | `lib/core/time/today_provider.dart` | new: `todayProvider` (see Providers). Re-emits on `AppLifecycleState.resumed` via `AppLifecycleListener` |
| core | `lib/core/db/converters.dart` | new: `UtcMillisConverter` (`DateTime` ↔ int millis, always UTC), `LocalDateConverter` (`LocalDate` ↔ `yyyy-MM-dd`) |
| core | `lib/core/db/app_database.dart` | modify: `@DriftDatabase(tables: [Habits], daos: [HabitsDao])`, `schemaVersion => 2`, `stepByStep` migration. (`core/db` is the one place allowed to import every feature's `data/` tables, because Drift needs a single database class.) |
| core | `lib/core/db/app_database.steps.dart` | new (generated by `make-migrations`) |
| core | `lib/core/widgets/habloom_logo.dart` | new: provisional flower (`CustomPainter`) + "Habloom" wordmark, from theme tokens |
| theme | `lib/app/theme/app_colors.dart` | modify: new tokens `surface` `#FFFFFF` (cards, inputs), `outline` `#ECE5D8` (card borders), `outlineStrong` `#DCD3C3` (input/chip borders), `surfaceMuted` `#EFE9DE` (segmented track), `logoPetal` `#F6B26B`, `logoCenter` `#FFE08A`; accent pairs (foreground / tint) listed below |
| theme | `lib/app/theme/habloom_colors.dart` | modify: add the new semantic tokens |
| theme | `lib/app/theme/habit_accent_colors.dart` | new: `HabitAccentColors` `ThemeExtension` with `foreground(HabitAccent)` / `tint(HabitAccent)` + `context.habitAccentColors` |
| theme | `lib/app/theme/app_theme.dart` | modify: register the extension; `inputDecorationTheme`, `segmentedButtonTheme`, `floatingActionButtonTheme` (dark `textPrimary` FAB, radius 20), `snackBarTheme`, `filledButtonTheme` (height 56, radius 18), `cardTheme` |
| app | `lib/app/router.dart` | modify: `rootNavigatorKey`; routes `/today/habits/new` and `/today/habits/:habitId/edit` with `parentNavigatorKey: rootNavigatorKey`, full-screen dialog pages → `HabitFormScreen`. `AppRoutes.newHabit`, `AppRoutes.editHabit(id)` |
| domain | `lib/features/habits/domain/habit.dart` | new: freezed `Habit {id, name, icon, schedule, startDate, sortOrder, archivedAt, createdAt, updatedAt}` + `isArchived`, `isScheduledOn(LocalDate)` |
| domain | `lib/features/habits/domain/schedule.dart` | new: `sealed class Schedule` (`DailySchedule`, `WeekdaysSchedule(Set<int>)`); `Schedule.fromWeekdays` (7 → daily, empty → `ArgumentError`); `includes(int isoWeekday)`, `weekdays` (sorted, Mon first), `toMask()` / `Schedule.fromMask(int)` |
| domain | `lib/features/habits/domain/habit_icon.dart` | new: `enum HabitAccent {green, blue, purple, indigo, orange, teal, rose, ochre}`; `enum HabitIcon` (24 values, `key`, `accent`, `fromKey`); `HabitIcon.defaultIcon = walk` |
| domain | `lib/features/habits/domain/habit_name.dart` | new: `HabitName.maxLength = 60`, `normalize(String)` (trim), `isValid(String)` |
| domain | `lib/features/habits/domain/habit_draft.dart` | new: freezed `HabitDraft {name, icon, mode (daily/specific), weekdays}` + `nameIsValid`, `weekdaysAreValid`, `isValid`, `toSchedule()`, `HabitDraft.initial()`, `HabitDraft.fromHabit(Habit)` |
| domain | `lib/features/habits/domain/today_sections.dart` | new: `TodaySections {scheduled, otherDays, archived}` + `TodaySections.from(List<Habit> ordered, LocalDate today)` |
| domain | `lib/features/habits/domain/reorder.dart` | new: `List<String> reorderWithinVisible({fullOrder, visibleOrder, from, to})` |
| domain | `lib/features/habits/domain/day_part.dart` | new: `enum DayPart {morning, afternoon, evening}`, `DayPart.at(DateTime local)`, `nextDayPartBoundary(DateTime)` |
| domain | `lib/features/habits/domain/habit_repository.dart` | new: `abstract interface class HabitRepository` with `watchAll()` (non-deleted, by `sortOrder`), `watchById(id)`, one-shot `getAll()` / `getById(id)` (used by the editor and by `reorderToday`/`saveOrder`; a Drift `watch().first` does not complete under the widget-test clock), `create({name, icon, schedule, startDate})`, `update(id, {name, icon, schedule})`, `archive(id)`, `restore(id)`, `softDelete(id)`, `saveOrder(List<String> ids)` |
| data | `lib/features/habits/data/habits_table.dart` | new: Drift `Habits` table (columns above) |
| data | `lib/features/habits/data/habits_dao.dart` | new: `HabitsDao` with `watchAll()` / `watchById(id)` queries (`deleted_at IS NULL ORDER BY sort_order`), `maxSortOrder()`, `insert`, `updateFields`, `setSortOrders` (transaction) |
| data | `lib/features/habits/data/habit_mapper.dart` | new: `HabitRow` ↔ `Habit` (unknown `icon_key` falls back to the default icon) |
| data | `lib/features/habits/data/drift_habit_repository.dart` | new: implements `HabitRepository`; takes `HabitsDao`, `Clock`, `IdGenerator`; sets `created_at`/`updated_at`/`deleted_at`/`archived_at` from `clock.now().toUtc()`; new habits get `max(sort_order) + 1` |
| application | `lib/features/habits/application/habit_repository_provider.dart` | new: `habitRepositoryProvider` |
| application | `lib/features/habits/application/habits_providers.dart` | new: `habitsProvider`, `todaySectionsProvider`, `dayPartProvider`, `habitProvider(id)` |
| application | `lib/features/habits/application/habit_editor_controller.dart` | new: `HabitEditorController` (family by `String? habitId`) |
| application | `lib/features/habits/application/habit_actions.dart` | new: `HabitActions` notifier: `archive`, `restore`, `delete`, `reorderToday(from, to)` |
| presentation | `lib/features/habits/presentation/today_screen.dart` | replace the placeholder: `CustomScrollView` with header, "Seus hábitos" + `SliverReorderableList`, empty states, collapsible sections, footer; FAB |
| presentation | `lib/features/habits/presentation/habit_form_screen.dart` | new: New/Edit form, `PopScope` discard guard, delete/discard dialogs, archive/restore |
| presentation | `lib/features/habits/presentation/habit_icon_visuals.dart` | new: `HabitIcon` → `IconData` (Lucide) and → l10n label; `scheduleSummary(Schedule, l10n)` ("Seg, Qua, Sex" / "Todos os dias") |
| presentation | `lib/features/habits/presentation/widgets/today_header.dart` | new: logo, long date, greeting |
| presentation | `lib/features/habits/presentation/widgets/habit_card.dart` | new: card (icon tile + name) with `ReorderableDelayedDragStartListener`, semantics custom actions "Mover para cima/baixo" |
| presentation | `lib/features/habits/presentation/widgets/habit_icon_tile.dart` | new: 44×44 tile, accent foreground on tint; `muted` variant for archived |
| presentation | `lib/features/habits/presentation/widgets/habit_section.dart` | new: collapsible "Outros dias (n)" / "Arquivados (n)", collapsed by default |
| presentation | `lib/features/habits/presentation/widgets/today_empty_state.dart` | new: "Nenhum hábito ainda" (with button) and "Dia livre" variants |
| presentation | `lib/features/habits/presentation/widgets/habit_icon_picker.dart` | new: 6-column grid of 48×48 toggle buttons with accessible names and selected state |
| presentation | `lib/features/habits/presentation/widgets/frequency_picker.dart` | new: `SegmentedButton` + 7 round weekday toggles (48 dp) + error text |
| l10n | `lib/l10n/app_pt.arb`, `app_en.arb` | new keys (below) |
| l10n | `lib/l10n/gen/*` | regenerated |
| docs | `docs/architecture/data-model.md`, `docs/design/design-system.md`, `docs/architecture/overview.md` | modify: final `habits` columns; new color tokens and accent palette; `todayProvider` / `core/db` importing feature tables |

### Icon set (`HabitIcon`, 4 rows of 6)

| # | key | Lucide | pt-BR label | en-US label | accent |
|---|---|---|---|---|---|
| 1 | `walk` | `footprints` | Caminhada | Walking | green |
| 2 | `water` | `droplet` | Água | Water | blue |
| 3 | `workout` | `dumbbell` | Treino | Workout | orange |
| 4 | `cycling` | `bike` | Ciclismo | Cycling | teal |
| 5 | `food` | `apple` | Alimentação | Nutrition | green |
| 6 | `health` | `heartPulse` | Saúde | Health | rose |
| 7 | `meditation` | `leaf` | Meditação | Meditation | green |
| 8 | `mind` | `brain` | Mente | Mind | purple |
| 9 | `sleep` | `moon` | Sono | Sleep | indigo |
| 10 | `wakeUp` | `sunrise` | Acordar cedo | Wake up early | ochre |
| 11 | `journal` | `notebookPen` | Diário | Journal | purple |
| 12 | `medication` | `pill` | Remédio | Medication | rose |
| 13 | `reading` | `bookOpen` | Leitura | Reading | purple |
| 14 | `study` | `graduationCap` | Estudo | Study | blue |
| 15 | `languages` | `languages` | Idiomas | Languages | blue |
| 16 | `coding` | `code` | Programação | Coding | indigo |
| 17 | `music` | `music` | Música | Music | rose |
| 18 | `art` | `palette` | Arte | Art | orange |
| 19 | `savings` | `piggyBank` | Poupar | Savings | ochre |
| 20 | `finances` | `wallet` | Finanças | Finances | ochre |
| 21 | `cleaning` | `sprayCan` | Limpeza | Cleaning | teal |
| 22 | `plants` | `sprout` | Plantas | Plants | green |
| 23 | `home` | `house` | Casa | Home | teal |
| 24 | `wellbeing` | `smile` | Bem-estar | Well-being | orange |

All 24 names exist in `lucide_icons_flutter` 3.1.25 (checked). Keys are persisted, so they never change once shipped.

### Accent palette (new tokens)

Foreground / tint. Five pairs come from the design canvas, three are new. Icon-on-tint contrast was checked against the 3:1 non-text minimum; all pairs are ≥ 4.2:1.

| Accent | Foreground | Tint | Contrast |
|---|---|---|---|
| green | `#2E7D50` | `#E3F0E6` | 4.29 |
| blue | `#2563A8` | `#E4EEF8` | 5.22 |
| purple | `#7A4BB0` | `#EFE7F8` | 5.04 |
| indigo | `#3B4A8C` | `#E6E9F6` | 6.82 |
| orange | `#B9520F` | `#FBEBDD` | 4.22 |
| teal | `#1F7A75` | `#E0F1EF` | 4.39 |
| rose | `#B03A5B` | `#F9E6EC` | 4.87 |
| ochre | `#8A6410` | `#F6EED9` | 4.64 |

Archived rows use the `muted` tile: `textSecondary` on `surfaceMuted`.

## Providers and state

| Provider | Type | Exposes |
|---|---|---|
| `todayProvider` (core) | `Stream<LocalDate>`, keepAlive | `clock.today()`, re-emitted at each local midnight and on app resume (deduplicated) |
| `habitRepositoryProvider` | `Provider<HabitRepository>`, keepAlive | `DriftHabitRepository(db.habitsDao, clock, idGenerator)`; tests can override |
| `habitsProvider` | `Stream<List<Habit>>` | `repository.watchAll()`: all non-deleted habits, active and archived, by `sortOrder` |
| `todaySectionsProvider` | `Future<TodaySections>` (re-evaluated on `habitsProvider` / `todayProvider` changes; the previous value is kept while refreshing, so there's no flicker) | `TodaySections.from(habits, today)` |
| `dayPartProvider` | `Stream<DayPart>` | `DayPart.at(now)`, re-emitted at 05:00/12:00/18:00/00:00 via `clockTicks` |
| `habitProvider(id)` | `Stream<Habit?>` family, autoDispose | `repository.watchById(id)` |
| `habitEditorControllerProvider(habitId)` | `AsyncNotifier<HabitEditorState>` family, autoDispose | state `{initial: HabitDraft, draft: HabitDraft, nameTouched, isArchived, isNew}`; getters `isDirty`, `canSave`, `showNameError`, `showWeekdaysError`; methods `setName`, `selectIcon`, `setDaily`, `setSpecific`, `toggleWeekday`, `save()` (create with `startDate = today` or update) |
| `habitActionsProvider` | `Notifier<void>` | `archive(id)`, `restore(id)`, `delete(id)`, `reorderToday(from, to)` (rebuilds today's list from `repository.watchAll()` and `clock.today()`, the same sources as `todaySectionsProvider`, runs `reorderWithinVisible`, calls `saveOrder`; it does not await `todayProvider`, which Riverpod 3 pauses while nothing listens). keepAlive, so a `ref.read(...notifier)` call is not disposed mid-await |

Drag feedback: `TodayScreen` keeps a local copy of the "Seus hábitos" list, updated right away in `onReorder` and replaced when `todaySectionsProvider` emits. This avoids the dropped card jumping back for a frame before the DB stream catches up. Collapsed/expanded state of the two sections is local widget state, and it is not persisted (spec: "collapsed by default").

Clock in tests: a new `test/helpers/fake_clock.dart` (`FakeClock` with `advance(Duration)`). `pumpHabloomApp` gains an optional `Clock clock` parameter next to `now`.

## l10n keys

Each key gets an `@key` description in `app_pt.arb`. Placeholders are typed.

| Key | pt-BR | en-US |
|---|---|---|
| `todayGreetingMorning` | Bom dia | Good morning |
| `todayGreetingAfternoon` | Boa tarde | Good afternoon |
| `todayGreetingEvening` | Boa noite | Good evening |
| `todayHeaderDate(weekday, day, month)` | {weekday}, {day} de {month} | {weekday}, {month} {day} |
| `weekdayLong(day)` select `mon…sun` | Segunda, Terça, Quarta, Quinta, Sexta, Sábado, Domingo | Monday … Sunday |
| `weekdayShort(day)` select | Seg, Ter, Qua, Qui, Sex, Sáb, Dom | Mon, Tue, Wed, Thu, Fri, Sat, Sun |
| `weekdayLetter(day)` select | S, T, Q, Q, S, S, D | M, T, W, T, F, S, S |
| `todayHabitsTitle` | Seus hábitos | Your habits |
| `todayOtherDays(count)` | Outros dias ({count}) | Other days ({count}) |
| `todayArchived(count)` | Arquivados ({count}) | Archived ({count}) |
| `todayFooter` | 1% melhor por dia = 37× melhor em um ano. | 1% better every day = 37× better in a year. |
| `todayAddHabit` | Adicionar novo hábito | Add new habit |
| `todayEmptyTitle` | Nenhum hábito ainda | No habits yet |
| `todayEmptyBody` | Comece pequeno: crie seu primeiro hábito e veja ele crescer. | Start small: create your first habit and watch it grow. |
| `todayFreeDayTitle` | Dia livre | Free day |
| `todayFreeDayBody` | Nenhum hábito programado para hoje. | No habits scheduled for today. |
| `habitMoveUp` | Mover para cima | Move up |
| `habitMoveDown` | Mover para baixo | Move down |
| `scheduleEveryDay` | Todos os dias | Every day |
| `scheduleSpecificDays` | Dias específicos | Specific days |
| `habitFormNewTitle` | Novo hábito | New habit |
| `habitFormEditTitle` | Editar hábito | Edit habit |
| `habitFormClose` | Fechar | Close |
| `habitFormNameLabel` | Qual hábito você quer construir? | What habit do you want to build? |
| `habitFormNameHint` | Ex.: Caminhar 15 minutos | E.g. Walk for 15 minutes |
| `habitFormNameHelper` | Dica: comece pequeno. Um passo fácil todo dia vale mais que um grande de vez em quando. | Tip: start small. An easy step every day beats a big one now and then. |
| `habitFormNameError` | Dê um nome ao seu hábito. | Give your habit a name. |
| `habitFormNameCounter(length, max)` | {length}/{max} | {length}/{max} |
| `habitFormIconLabel` | Ícone | Icon |
| `habitFormFrequencyLabel` | Frequência | Frequency |
| `habitFormWeekdaysError` | Escolha pelo menos um dia. | Pick at least one day. |
| `habitFormStreakInfo` | Sua sequência começa no primeiro check-in. Com 21 dias seguidos você ganha um escudo extra contra dias ruins. | Your streak starts with your first check-in. After 21 days in a row you earn an extra shield against bad days. |
| `habitFormCreate` | Criar hábito | Create habit |
| `habitFormSave` | Salvar | Save |
| `habitFormArchive` | Arquivar hábito | Archive habit |
| `habitFormRestore` | Restaurar hábito | Restore habit |
| `habitFormDelete` | Excluir hábito | Delete habit |
| `habitDeleteTitle` | Excluir hábito? | Delete habit? |
| `habitDeleteBody` | Esse hábito e todo o histórico dele vão sumir do app. Essa ação não pode ser desfeita. | This habit and all its history will be removed from the app. This can't be undone. |
| `habitDeleteConfirm` | Excluir | Delete |
| `commonCancel` | Cancelar | Cancel |
| `habitDiscardTitle` | Descartar alterações? | Discard changes? |
| `habitDiscardConfirm` | Descartar | Discard |
| `habitArchivedSnackbar` | Hábito arquivado | Habit archived |
| `commonUndo` | Desfazer | Undo |
| `habitIconLabel(icon)` select over the 24 keys | labels from the icon table | labels from the icon table |

"Criar hábito" on the empty state reuses `habitFormCreate`. The month name in the header comes from `DateFormat.MMMM(localeName)` (intl data is loaded by `GlobalMaterialLocalizations`): "outubro" / "October".

## New dependencies

None at runtime. Everything uses packages already in `pubspec.yaml` (drift, riverpod, freezed, go_router, intl, lucide_icons_flutter, uuid).

Dev only: `fake_async` (already a transitive dependency of `flutter_test`, same version), made direct so the timer tests can import `fakeAsync` without breaking `depend_on_referenced_packages`.

## Test plan

New helpers: `test/helpers/fake_clock.dart`; `test/helpers/habit_fixtures.dart` (`seedHabit(db, …)` through the real repository, with a pinned clock); `test/helpers/test_database.dart` gains `createFileTestDatabase(File)` for restart tests.

| AC | Test type | Test file / what it checks |
|---|---|---|
| AC1 | widget | `test/features/habits/presentation/today_screen_test.dart`: empty DB → "Nenhum hábito ainda", body text, "Criar hábito" button. Tapping it shows `HabitFormScreen` titled "Novo hábito" |
| AC2 | widget | `habit_form_screen_test.dart`: type name, keep default icon and "Todos os dias", tap "Criar hábito" → form closes, the card is the **last** item in "Seus hábitos" (two seeded habits first). `drift_habit_repository_test.dart`: `create` sets `sort_order = max + 1` |
| AC3 | unit + widget | `test/features/habits/domain/habit_name_test.dart` (trim, blank, 60/61 chars) and `habit_draft_test.dart`. Widget: `"   "` → button disabled; `"  Ler  "` saved as `"Ler"` (read back from the repository); entering 70 chars leaves 60 in the field; counter hidden below 50 chars and shown at 50 |
| AC4 | unit + widget | `schedule_test.dart`: `fromWeekdays({})` throws, 7 days → `DailySchedule`, mask round-trip for every single day plus 127. Widget: "Dias específicos" + deselect all → "Escolha pelo menos um dia." shown, button disabled; select all 7 → saved habit's schedule is `DailySchedule`, row has `schedule_type = 'daily'`, `weekdays_mask = 127` |
| AC5 | unit + widget | `today_sections_test.dart` (table-driven): Mon/Wed/Fri habit on Tue 2026-10-13 → `otherDays`; on Wed 2026-10-14 → `scheduled`. Widget: same habit with clock pinned to Tuesday vs Wednesday |
| AC6 | unit + data | `habit_editor_controller_test.dart`: `save()` on a new draft with `FixedClock(2026-10-15)` → `startDate == 2026-10-15`. `today_sections_test.dart`: today before `startDate` → not scheduled (in `otherDays`) |
| AC7 | unit + widget | `test/core/time/clock_ticker_test.dart` (`fakeAsync`): emits at once and again at local midnight, `nextLocalMidnight` across month/year ends and a DST day. Widget: `FakeClock` at 2026-10-15 23:59 (Thu) with a Thu-only and a Fri-only habit → advance clock 1 min + `tester.pump(1 min)` → header shows "Sexta, 16 de outubro" and only the Fri habit is listed |
| AC8 | widget | `habit_form_screen_test.dart`: tap a card → "Editar hábito", prefilled; change name, icon and frequency, "Salvar" → Today shows the new name and icon tile; a changed frequency that excludes today moves it to "Outros dias" |
| AC9 | widget | edit name → tap close → "Descartar alterações?"; "Cancelar" stays, "Descartar" closes. Same with simulated system back (`tester.binding.handlePopRoute()`). Without changes, close and back pop at once (no dialog) |
| AC10 | widget + data | archive from Edit → back on Today, card gone, snackbar "Hábito arquivado" + "Desfazer"; tap "Desfazer" → card returns in the same position. Also restore via "Arquivados" → Edit → "Restaurar hábito". Repository test: `archive` / `restore` keep `start_date` and `sort_order` |
| AC11 | widget + data | delete → "Excluir hábito?" → "Excluir" → gone from Today and from both sections. `drift_habit_repository_test.dart`: after `softDelete`, a raw `select(habits)` still returns the row with `deleted_at` set, and `watchAll` excludes it |
| AC12 | widget | habits only on other weekdays → "Dia livre" / "Nenhum hábito programado para hoje." and "Outros dias (n)" below |
| AC13 | widget | 2 other-day + 1 archived habits: headers "Outros dias (2)", "Arquivados (1)"; rows hidden until tapped; sections absent when empty; tapping an other-day row opens Edit with "Arquivar hábito", an archived row opens Edit with "Restaurar hábito"; other-day rows show "Seg, Qua, Sex" |
| AC14 | unit + widget | `reorder_test.dart`: A,B,C move C(2)→0 → C,A,B. Widget: long-press C and drag above A (`tester.timedDrag` / gesture with `kLongPressTimeout`) → order C,A,B. Restart: file-backed DB, dispose the app (`pumpWidget(SizedBox())`), reopen a new `AppDatabase` on the same file and re-pump → still C,A,B. Semantics: perform the "Mover para cima" custom action on C twice (via `SemanticsOwner.performAction` with `CustomSemanticsAction.getIdentifier`) → C,A,B; "Mover para baixo" reverses it |
| AC15 | unit + data | `reorder_test.dart` (table-driven), full order A,X,B with X hidden: move B above A → B,A,X (B lands right above A); move A below B → X,B,A (A lands right after the last visible habit); hidden archived/other-day habits keep their relative order in every case; move to the end of visible; move to the same index is a no-op. `habit_actions_test.dart`: `reorderToday` persists the full order, X's relative order unchanged |
| AC16 | data | `test/core/db/migration_test.dart`: `SchemaVerifier` v1 → v2 + `validateDatabaseSchema()`; `app_database_test.dart` updated to `schemaVersion == 2`. `drift_habit_repository_test.dart`: `id` is a UUIDv7 (version nibble 7), `created_at == updated_at` on insert, `updated_at` advances on update, `deleted_at` null until delete |
| AC17 | unit + widget | the existing ARB parity test covers all new keys. `today_screen_test.dart` and `habit_form_screen_test.dart` each have an en-US smoke test ("Good morning", "Your habits", "New habit", "Create habit", "Thursday, October 15") |
| AC18 | unit + widget | `day_part_test.dart` (table-driven): 04:59 → evening, 05:00 → morning, 11:59 → morning, 12:00 → afternoon, 17:59 → afternoon, 18:00 → evening, 00:00 → evening; `nextDayPartBoundary`. Widget: header shows "Bom dia" at 09:00 and "Boa noite" after advancing a `FakeClock` past 18:00 |

Supporting tests: `test/core/db/converters_test.dart` (millis UTC round-trip, LocalDate text round-trip), `habit_icon_test.dart` (24 unique keys, `fromKey` round-trip, unknown key → null), `habit_mapper_test.dart`, `test/app/theme/app_theme_test.dart` (accent extension registered, every `HabitAccent` resolves), a widget test that every icon button and the weekday buttons have semantic labels and a ≥48 dp hit area (`meetsGuideline(androidTapTargetGuideline)` and `labeledTapTargetGuideline`).

No goldens in this spec. The prototype elements that need visual checks (progress ring, flame) come in spec 002. The layout is checked manually on the emulator during `/verify`.

## Risks and mitigations

- **Drag-and-drop in widget tests** with `SliverReorderableList` + delayed start can be flaky. Mitigation: drive it with an explicit long-press gesture (`startGesture`, `pump(kLongPressTimeout)`, `moveBy`, `up`). Keep the domain function as the main AC14/15 coverage, and do a manual check on the emulator.
- **Custom semantics actions in tests** have no high-level `WidgetTester` API. Mitigation: look up the node with `tester.getSemantics` and call `SemanticsOwner.performAction`. If that is unreliable, also unit-test the action callbacks wired to `reorderToday`.
- **Midnight timer while the app is backgrounded:** Android may freeze the process, so the timer can fire late or never. Mitigation: `todayProvider` also re-reads the clock on `AppLifecycleState.resumed`, and it deduplicates equal dates.
- **`make-migrations` output paths** (steps file, generated test helpers) depend on the drift_dev version. Mitigation: run it once in the migration task, commit whatever it generates, and point the migration test at it. CI's codegen staleness check catches drift.
- **Drift `withLength`** is checked by Drift at insert time, not as an SQL constraint. Mitigation: the domain validates first, so the repository never receives an invalid name. A repository test checks that a 61-char name is rejected.
- **`core/db` importing feature tables** might look like a layering violation. It is the documented exception (one Drift database). It is recorded in `overview.md`, so no ADR is needed, since ADR 0002/0004 already imply a single `AppDatabase` in `core/db`.
- **Icon/label drift between the enum, Lucide mapping and ARB select:** a unit test checks that every `HabitIcon` has an `IconData` and a non-empty localized label in both locales.
