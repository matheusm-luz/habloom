import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/backup/data/backup_row_mapper.dart';

import '../../../helpers/backup_fixtures.dart';

void main() {
  final deleted = DateTime.utc(2026, 10, 20, 11);

  group('habit', () {
    final cases = {
      'active, daily, no reminder': backupHabit(id: 'a'),
      'weekdays with a 07:30 reminder': backupHabit(
        id: 'b',
        scheduleType: 'weekdays',
        weekdaysMask: 21,
        reminderTime: const LocalTime(7, 30),
      ),
      'archived with an unknown icon key': backupHabit(
        id: 'c',
        iconKey: 'not-a-known-icon',
        archivedAt: deleted,
        sortOrder: 3,
        startDate: LocalDate(2025, 2, 28),
      ),
      'deleted': backupHabit(id: 'd', deletedAt: deleted, updatedAt: deleted),
    };
    for (final MapEntry(key: name, value: habit) in cases.entries) {
      test('$name: record → row → record is equal', () {
        final row = habitRowFromBackup(habit);

        expect(row.id, habit.id);
        expect(row.iconKey, habit.iconKey);
        expect(row.deletedAt, habit.deletedAt);
        expect(row.reminderTime, habit.reminderTime);
        expect(backupHabitFromRow(row), habit);
      });
    }
  });

  group('check-in', () {
    final cases = {
      'live': backupCheckIn(
        id: 'c1',
        habitId: 'a',
        date: LocalDate(2026, 10, 14),
        completedAt: DateTime.utc(2026, 10, 14, 22),
      ),
      'deleted': backupCheckIn(
        id: 'c2',
        habitId: 'a',
        date: LocalDate(2026, 10, 15),
        deletedAt: deleted,
        updatedAt: deleted,
      ),
    };
    for (final MapEntry(key: name, value: checkIn) in cases.entries) {
      test('$name: record → row → record is equal', () {
        final row = checkInRowFromBackup(checkIn);

        expect(row.habitId, checkIn.habitId);
        expect(row.date, checkIn.date);
        expect(row.deletedAt, checkIn.deletedAt);
        expect(backupCheckInFromRow(row), checkIn);
      });
    }
  });
}
