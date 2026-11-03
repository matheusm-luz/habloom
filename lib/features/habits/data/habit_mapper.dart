import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

/// Converts between `habits` rows and [Habit].
abstract final class HabitMapper {
  static const dailyType = 'daily';
  static const weekdaysType = 'weekdays';

  /// The domain habit of [row]. The schedule comes from `weekdays_mask`
  /// (127 is daily). An unknown `icon_key` falls back to the default icon.
  static Habit fromRow(HabitRow row) => Habit(
    id: row.id,
    name: row.name,
    icon: HabitIcon.fromKey(row.iconKey) ?? HabitIcon.defaultIcon,
    schedule: Schedule.fromMask(row.weekdaysMask),
    startDate: row.startDate,
    sortOrder: row.sortOrder,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    archivedAt: row.archivedAt,
    reminderTime: row.reminderTime,
  );

  /// The row of [habit], not deleted.
  static HabitRow toRow(Habit habit) => HabitRow(
    id: habit.id,
    createdAt: habit.createdAt,
    updatedAt: habit.updatedAt,
    name: habit.name,
    iconKey: habit.icon.key,
    scheduleType: scheduleTypeOf(habit.schedule),
    weekdaysMask: habit.schedule.toMask(),
    startDate: habit.startDate,
    sortOrder: habit.sortOrder,
    archivedAt: habit.archivedAt,
    reminderTime: habit.reminderTime,
  );

  /// The `schedule_type` value of [schedule].
  static String scheduleTypeOf(Schedule schedule) => switch (schedule) {
    DailySchedule() => dailyType,
    WeekdaysSchedule() => weekdaysType,
  };
}
