import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/agenda/domain/garden_level.dart';
import 'package:habloom/features/agenda/domain/month_grid.dart';
import 'package:habloom/features/checkins/domain/check_in_window.dart';
import 'package:habloom/features/habits/domain/daily_progress.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:meta/meta.dart';

/// One date of the shown month with its progress and garden level.
@immutable
final class GardenDay {
  const new({
    required this.date,
    required this.isToday,
    required this.isFuture,
    required this.progress,
    required this.level,
  });

  final LocalDate date;
  final bool isToday;
  final bool isFuture;

  /// Done of total habits that count on [date] ([Habit.countsOn]).
  final DailyProgress progress;

  /// The garden level; `null` for future dates.
  final GardenLevel? level;

  @override
  bool operator ==(Object other) =>
      other is GardenDay &&
      other.date == date &&
      other.isToday == isToday &&
      other.isFuture == isFuture &&
      other.progress == progress &&
      other.level == level;

  @override
  int get hashCode => Object.hash(date, isToday, isFuture, progress, level);

  @override
  String toString() => 'GardenDay($date, $progress, $level)';
}

/// The state of a habit on a date of the day details.
enum AgendaRowState {
  /// A live check-in on the date.
  done,

  /// A past date without a check-in.
  missed,

  /// Today, without a check-in yet.
  pending,

  /// A future date.
  scheduled,
}

/// A habit in the day details.
@immutable
final class AgendaRow {
  const new({required this.habit, required this.state, required this.editable});

  final Habit habit;
  final AgendaRowState state;

  /// Whether the check-in may be toggled ([CheckInWindow.canEdit]).
  final bool editable;

  @override
  bool operator ==(Object other) =>
      other is AgendaRow &&
      other.habit == habit &&
      other.state == state &&
      other.editable == editable;

  @override
  int get hashCode => Object.hash(habit, state, editable);
}

/// The selected date: its day and one row per habit that counts on it, in
/// the user's order.
@immutable
final class DayDetails {
  const new({required this.day, required this.rows});

  final GardenDay day;
  final List<AgendaRow> rows;

  bool get hasEditableRows => rows.any((row) => row.editable);
}

/// The months the Agenda can show: from the month of the earliest start date
/// among non-deleted habits (archived included) to the current month.
@immutable
final class AgendaRange {
  const new({required this.first, required this.last});

  /// The range for [habits] on [today]; only the current month when there
  /// is no habit (or every habit starts this month or later).
  factory from(List<Habit> habits, LocalDate today) {
    final last = YearMonth.of(today);
    var first = last;
    for (final habit in habits) {
      final start = YearMonth.of(habit.startDate);
      if (start.isBefore(first)) first = start;
    }
    return AgendaRange(first: first, last: last);
  }

  final YearMonth first;
  final YearMonth last;

  /// [month] moved into the range: the nearest end when outside it.
  YearMonth clamp(YearMonth month) {
    if (month.isBefore(first)) return first;
    if (month.isAfter(last)) return last;
    return month;
  }

  @override
  bool operator ==(Object other) =>
      other is AgendaRange && other.first == first && other.last == last;

  @override
  int get hashCode => Object.hash(first, last);

  @override
  String toString() => 'AgendaRange($first..$last)';
}

/// Everything the Agenda shows for one month.
@immutable
final class AgendaPage {
  const new({
    required this.month,
    required this.range,
    required this.cells,
    required this.floweredDays,
    required this.selected,
    required this.hasHabits,
  });

  /// Builds the page of [month] (clamped into the range) on [today].
  ///
  /// [habits] are the non-deleted habits in the user's order;
  /// [completedDates] the completed dates of each habit, keyed by habit id.
  /// [selected] gives the day details when it falls in the shown month.
  factory from({
    required List<Habit> habits,
    required Map<String, Set<LocalDate>> completedDates,
    required LocalDate today,
    required YearMonth month,
    required LocalDate? selected,
  }) {
    final range = AgendaRange.from(habits, today);
    final shown = range.clamp(month);

    bool isDone(Habit habit, LocalDate date) =>
        completedDates[habit.id]?.contains(date) ?? false;

    GardenDay dayOf(LocalDate date) {
      final counted = habits.where((h) => h.countsOn(date)).toList();
      final done = counted.where((h) => isDone(h, date)).length;
      final isFuture = date.isAfter(today);
      return GardenDay(
        date: date,
        isToday: date == today,
        isFuture: isFuture,
        progress: DailyProgress(done: done, total: counted.length),
        level: isFuture
            ? null
            : GardenLevel.of(done: done, total: counted.length),
      );
    }

    final cells = [
      for (final date in monthGridCells(shown))
        if (date == null) null else dayOf(date),
    ];

    DayDetails? details;
    if (selected != null && shown.contains(selected)) {
      details = DayDetails(
        day: cells.firstWhere((cell) => cell?.date == selected)!,
        rows: List.unmodifiable([
          for (final habit in habits)
            if (habit.countsOn(selected))
              AgendaRow(
                habit: habit,
                state: switch (selected) {
                  _ when isDone(habit, selected) => AgendaRowState.done,
                  _ when selected.isAfter(today) => AgendaRowState.scheduled,
                  _ when selected == today => AgendaRowState.pending,
                  _ => AgendaRowState.missed,
                },
                editable: CheckInWindow.canEdit(
                  habit: habit,
                  date: selected,
                  today: today,
                ),
              ),
        ]),
      );
    }

    return AgendaPage(
      month: shown,
      range: range,
      cells: List.unmodifiable(cells),
      floweredDays: cells
          .where((cell) => cell?.level == GardenLevel.flower)
          .length,
      selected: details,
      hasHabits: habits.isNotEmpty,
    );
  }

  /// The shown month, inside [range].
  final YearMonth month;

  final AgendaRange range;

  /// One cell per [monthGridCells] slot: `null` outside the month.
  final List<GardenDay?> cells;

  /// Dates of [month] up to today whose level is [GardenLevel.flower].
  final int floweredDays;

  /// The selected date's details; `null` when none is selected or it is
  /// outside [month].
  final DayDetails? selected;

  /// Whether there is at least one non-deleted habit.
  final bool hasHabits;

  bool get canShowPrevious => month.isAfter(range.first);

  bool get canShowNext => month.isBefore(range.last);
}
