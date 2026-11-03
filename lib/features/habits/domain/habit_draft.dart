import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/habit_name.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

part 'habit_draft.freezed.dart';

/// Which frequency option the form shows.
enum ScheduleMode { daily, specific }

/// The editable values of the New / Edit habit form.
///
/// [name] is kept as typed (not trimmed). [weekdays] is the selection the
/// weekday buttons show: all 7 in daily mode, so switching to specific mode
/// starts from every day selected. [reminderTime] is kept while
/// [reminderOn] is false, so turning the switch off and on again inside the
/// form restores the chosen time.
@freezed
abstract class HabitDraft with _$HabitDraft {
  const factory({
    required String name,
    required HabitIcon icon,
    required ScheduleMode mode,
    required Set<int> weekdays,
    @Default(false) bool reminderOn,
    @Default(LocalTime.defaultReminder) LocalTime reminderTime,
  }) = _HabitDraft;

  const new _();

  /// A blank form: no name, the default icon, every day.
  factory initial() => const HabitDraft(
    name: '',
    icon: HabitIcon.defaultIcon,
    mode: ScheduleMode.daily,
    weekdays: _allDays,
  );

  /// The form prefilled with [habit]'s values.
  factory fromHabit(Habit habit) => HabitDraft(
    name: habit.name,
    icon: habit.icon,
    mode: switch (habit.schedule) {
      DailySchedule() => ScheduleMode.daily,
      WeekdaysSchedule() => ScheduleMode.specific,
    },
    weekdays: habit.schedule.weekdays.toSet(),
    reminderOn: habit.reminderTime != null,
    reminderTime: habit.reminderTime ?? LocalTime.defaultReminder,
  );

  static const _allDays = {1, 2, 3, 4, 5, 6, 7};

  bool get nameIsValid => HabitName.isValid(name);

  /// False only in specific mode with no day selected.
  bool get weekdaysAreValid =>
      mode == ScheduleMode.daily || weekdays.isNotEmpty;

  bool get isValid => nameIsValid && weekdaysAreValid;

  /// The schedule to save. All 7 days in specific mode give a
  /// [DailySchedule]. Throws an [ArgumentError] if [weekdaysAreValid] is
  /// false.
  Schedule toSchedule() => switch (mode) {
    ScheduleMode.daily => const DailySchedule(),
    ScheduleMode.specific => Schedule.fromWeekdays(weekdays),
  };

  /// The reminder to save: [reminderTime] when [reminderOn], else `null`.
  LocalTime? toReminder() => reminderOn ? reminderTime : null;
}
