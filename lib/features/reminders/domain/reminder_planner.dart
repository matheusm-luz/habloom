import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/streaks/domain/streak_calculator.dart';

/// How many days ahead reminders are planned, today included.
const int reminderHorizonDays = 14;

/// The most reminders planned at once, across every habit.
const int maxPlannedReminders = 300;

/// The reminders the app wants for [habits] from [now] on: one per habit on
/// each date of the horizon (today … today + [horizonDays] − 1) when
///
/// - the habit has a reminder and is not archived (deleted habits are simply
///   absent from [habits]);
/// - the date is a scheduled day of the habit;
/// - the date has no check-in in [completedDates] (keyed by habit id);
/// - for today, the reminder minute is still ahead of [now].
///
/// The body is [ReminderBody.atRisk] when the habit's streak is at risk on
/// that date, from the known check-ins, assuming no new ones. The result is
/// sorted by date, time and habit order, and keeps the nearest [maxTotal].
List<PlannedReminder> planReminders({
  required Iterable<Habit> habits,
  required Map<String, Set<LocalDate>> completedDates,
  required DateTime now,
  int horizonDays = reminderHorizonDays,
  int maxTotal = maxPlannedReminders,
}) {
  final today = LocalDate.fromDateTime(now);
  final nowTime = LocalTime.fromDateTime(now);
  final planned = <(Habit, PlannedReminder)>[];

  for (final habit in habits) {
    final time = habit.reminderTime;
    if (time == null || habit.isArchived) continue;
    final completed = completedDates[habit.id] ?? const <LocalDate>{};

    for (var i = 0; i < horizonDays; i++) {
      final date = today.plusDays(i);
      if (!habit.isScheduledOn(date) || completed.contains(date)) continue;
      if (date == today && time.compareTo(nowTime) <= 0) continue;

      final atRisk = StreakCalculator.compute(
        startDate: habit.startDate,
        isScheduled: habit.isScheduledOn,
        completedDates: completed,
        today: date,
      ).atRisk;
      planned.add((
        habit,
        PlannedReminder(
          habitId: habit.id,
          date: date,
          time: time,
          title: habit.name,
          body: atRisk ? ReminderBody.atRisk : ReminderBody.normal,
        ),
      ));
    }
  }

  planned.sort((a, b) {
    final (habitA, reminderA) = a;
    final (habitB, reminderB) = b;
    final byDate = reminderA.date.compareTo(reminderB.date);
    if (byDate != 0) return byDate;
    final byTime = reminderA.time.compareTo(reminderB.time);
    if (byTime != 0) return byTime;
    final byOrder = habitA.sortOrder.compareTo(habitB.sortOrder);
    if (byOrder != 0) return byOrder;
    return habitA.id.compareTo(habitB.id);
  });
  return [for (final (_, reminder) in planned.take(maxTotal)) reminder];
}
