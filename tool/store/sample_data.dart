import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

import '../../test/helpers/check_in_fixtures.dart';
import '../../test/helpers/habit_fixtures.dart';

/// The "now" of every store screenshot: a Tuesday morning in late October,
/// so the Agenda month already has three weeks of garden.
final DateTime screenshotNow = DateTime(2026, 10, 20, 9);

LocalDate get _today => LocalDate.fromDateTime(screenshotNow);

/// One sample habit: names in both languages and which past days it was
/// done (`done(daysAgo)`); today (`daysAgo == 0`) included.
typedef _Sample = ({
  String pt,
  String en,
  HabitIcon icon,
  Schedule schedule,
  LocalTime? reminder,
  bool Function(int daysAgo) done,
});

final List<_Sample> _samples = [
  (
    pt: 'Beber 2 L de água',
    en: 'Drink 2 L of water',
    icon: HabitIcon.water,
    schedule: const DailySchedule(),
    reminder: const LocalTime(9, 30),
    // A long streak, done today.
    done: (d) => d != 41 && d != 37,
  ),
  (
    pt: 'Caminhar 20 minutos',
    en: 'Walk 20 minutes',
    icon: HabitIcon.walk,
    schedule: const DailySchedule(),
    reminder: const LocalTime(18, 0),
    // A streak the shield kept alive, not done yet today.
    done: (d) => d > 0 && d != 6 && d % 9 != 4,
  ),
  (
    pt: 'Ler 10 páginas',
    en: 'Read 10 pages',
    icon: HabitIcon.reading,
    schedule: const DailySchedule(),
    reminder: null,
    done: (d) => d % 4 != 3,
  ),
  (
    pt: 'Meditar',
    en: 'Meditate',
    icon: HabitIcon.meditation,
    schedule: const DailySchedule(),
    reminder: const LocalTime(7, 0),
    done: (d) => d % 3 != 1,
  ),
  (
    pt: 'Treino de força',
    en: 'Strength training',
    icon: HabitIcon.workout,
    schedule: Schedule.fromWeekdays(const [
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
    ]),
    reminder: null,
    done: (d) => d % 5 != 2,
  ),
];

/// Days (as days ago) with no check-in at all: soil in the Agenda garden.
const Set<int> _soilDays = {13};

/// Days (as days ago) when only the first habit was done: a sprout.
const Set<int> _sproutDays = {9, 16};

/// Seeds the sample habits (in [languageCode]) and 50 days of check-ins
/// into [db]. Returns the habits in order; the second one is the one the
/// habit detail screenshot shows. No personal data.
Future<List<Habit>> seedSampleData(AppDatabase db, String languageCode) async {
  final clock = FixedClock(screenshotNow);
  final start = _today.minusDays(50);
  final habits = <Habit>[];
  for (final (index, sample) in _samples.indexed) {
    final habit = await seedHabit(
      db,
      name: languageCode == 'pt' ? sample.pt : sample.en,
      icon: sample.icon,
      schedule: sample.schedule,
      startDate: start,
      reminderTime: sample.reminder,
      clock: clock,
    );
    final dates = [
      for (var daysAgo = 50; daysAgo >= 0; daysAgo--)
        if (sample.done(daysAgo) &&
            !_soilDays.contains(daysAgo) &&
            !(index > 0 && _sproutDays.contains(daysAgo)) &&
            sample.schedule.includes(_today.minusDays(daysAgo).weekday))
          _today.minusDays(daysAgo),
    ];
    await seedCheckIns(db, habit, dates, clock: clock);
    habits.add(habit);
  }
  return habits;
}
