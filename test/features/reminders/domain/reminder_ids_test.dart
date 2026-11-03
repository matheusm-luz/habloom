import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_ids.dart';

void main() {
  PlannedReminder reminder(String habitId, LocalDate date) => PlannedReminder(
    habitId: habitId,
    date: date,
    time: LocalTime.defaultReminder,
    title: habitId,
    body: ReminderBody.normal,
  );

  group('reminderId', () {
    test('is stable across runs', () {
      // FNV-1a 32-bit of "h1|2026-11-04", computed independently.
      expect(reminderId('h1', LocalDate(2026, 11, 4)), 293431832);
    });

    test('is non-negative and below 2^31', () {
      for (var i = 0; i < 500; i++) {
        final id = reminderId('habit-$i', LocalDate(2026, 11, 3).plusDays(i));
        expect(id, inInclusiveRange(0, 0x7fffffff));
      }
    });

    test('masks the top bit', () {
      expect(
        reminderId('h1', LocalDate(2026, 11, 4), hash: (_) => 0xffffffff),
        0x7fffffff,
      );
    });

    test('different dates give different ids', () {
      expect(
        reminderId('h1', LocalDate(2026, 11, 4)),
        isNot(reminderId('h1', LocalDate(2026, 11, 5))),
      );
    });
  });

  group('assignIds', () {
    final plan = [
      reminder('h1', LocalDate(2026, 11, 4)),
      reminder('h2', LocalDate(2026, 11, 4)),
      reminder('h3', LocalDate(2026, 11, 4)),
    ];

    test('uses the natural ids when there is no clash', () {
      expect(
        assignIds(plan).map((r) => r.id),
        plan.map((r) => reminderId(r.habitId, r.date)),
      );
    });

    test('probes past a forced collision; the first keeps its id', () {
      final ids = assignIds(plan, hash: (_) => 41).map((r) => r.id).toList();
      expect(ids, [41, 42, 43]);
    });

    test('wraps at 2^31', () {
      final ids = assignIds(
        plan.take(2),
        hash: (_) => 0x7fffffff,
      ).map((r) => r.id);
      expect(ids, [0x7fffffff, 0]);
    });

    test('avoids reserved ids', () {
      final ids = assignIds(
        plan.take(1),
        reserved: {41, 42},
        hash: (_) => 41,
      ).map((r) => r.id);
      expect(ids, [43]);
    });

    test('keeps each reminder with its id, in plan order', () {
      expect(assignIds(plan).map((r) => r.reminder), plan);
    });
  });
}
