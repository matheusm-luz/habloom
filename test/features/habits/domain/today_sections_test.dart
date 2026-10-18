import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/domain/habit_icon.dart';
import 'package:habloom/features/habits/domain/schedule.dart';
import 'package:habloom/features/habits/domain/today_sections.dart';

void main() {
  final instant = DateTime.utc(2026, 10);
  final tuesday = LocalDate(2026, 10, 13);
  final wednesday = LocalDate(2026, 10, 14);
  final monWedFri = Schedule.fromWeekdays(const {1, 3, 5});

  Habit habit(
    String id, {
    Schedule schedule = const DailySchedule(),
    LocalDate? startDate,
    bool archived = false,
  }) => Habit(
    id: id,
    name: id,
    icon: HabitIcon.walk,
    schedule: schedule,
    startDate: startDate ?? LocalDate(2026, 10, 1),
    sortOrder: 0,
    createdAt: instant,
    updatedAt: instant,
    archivedAt: archived ? instant : null,
  );

  List<String> ids(List<Habit> habits) => [for (final h in habits) h.id];

  final cases =
      <
        ({
          String description,
          List<Habit> habits,
          LocalDate today,
          List<String> scheduled,
          List<String> otherDays,
          List<String> archived,
        })
      >[
        (
          description: 'Mon/Wed/Fri on a Tuesday is under other days',
          habits: [habit('a', schedule: monWedFri)],
          today: tuesday,
          scheduled: [],
          otherDays: ['a'],
          archived: [],
        ),
        (
          description: 'Mon/Wed/Fri on a Wednesday is scheduled',
          habits: [habit('a', schedule: monWedFri)],
          today: wednesday,
          scheduled: ['a'],
          otherDays: [],
          archived: [],
        ),
        (
          description: 'today before the start date is under other days',
          habits: [habit('a', startDate: wednesday)],
          today: tuesday,
          scheduled: [],
          otherDays: ['a'],
          archived: [],
        ),
        (
          description: 'archived goes to archived only, whatever its schedule',
          habits: [
            habit('a', archived: true),
            habit('b', schedule: monWedFri, archived: true),
          ],
          today: wednesday,
          scheduled: [],
          otherDays: [],
          archived: ['a', 'b'],
        ),
        (
          description: 'input order is kept inside each section',
          habits: [
            habit('c'),
            habit('x', schedule: monWedFri),
            habit('z', archived: true),
            habit('a'),
            habit('y', startDate: wednesday),
            habit('w', archived: true),
            habit('b'),
          ],
          today: tuesday,
          scheduled: ['c', 'a', 'b'],
          otherDays: ['x', 'y'],
          archived: ['z', 'w'],
        ),
        (
          description: 'empty input gives three empty lists',
          habits: [],
          today: tuesday,
          scheduled: [],
          otherDays: [],
          archived: [],
        ),
      ];

  for (final c in cases) {
    test(c.description, () {
      final sections = TodaySections.from(c.habits, c.today);
      expect(ids(sections.scheduled), c.scheduled, reason: 'scheduled');
      expect(ids(sections.otherDays), c.otherDays, reason: 'otherDays');
      expect(ids(sections.archived), c.archived, reason: 'archived');
    });
  }

  test('hasActive is true when an active habit exists', () {
    expect(TodaySections.from(const [], tuesday).hasActive, isFalse);
    expect(
      TodaySections.from([habit('a', archived: true)], tuesday).hasActive,
      isFalse,
    );
    expect(
      TodaySections.from([habit('a', schedule: monWedFri)], tuesday).hasActive,
      isTrue,
    );
  });
}
