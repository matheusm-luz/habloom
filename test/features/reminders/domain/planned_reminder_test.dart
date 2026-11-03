import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';

void main() {
  final reminder = PlannedReminder(
    habitId: 'h1',
    date: LocalDate(2026, 11, 4),
    time: LocalTime.defaultReminder,
    title: 'Ler',
    body: ReminderBody.normal,
  );

  PlannedReminder copy({
    String? habitId,
    LocalDate? date,
    LocalTime? time,
    String? title,
    ReminderBody? body,
  }) => PlannedReminder(
    habitId: habitId ?? reminder.habitId,
    date: date ?? reminder.date,
    time: time ?? reminder.time,
    title: title ?? reminder.title,
    body: body ?? reminder.body,
  );

  group('equality', () {
    test('equal fields give equal reminders and hash codes', () {
      expect(copy(), reminder);
      expect(copy().hashCode, reminder.hashCode);
    });

    for (final (field, other) in [
      ('habit id', () => copy(habitId: 'h2')),
      ('date', () => copy(date: LocalDate(2026, 11, 5))),
      ('time', () => copy(time: const LocalTime(8, 1))),
      ('title', () => copy(title: 'Correr')),
      ('body', () => copy(body: ReminderBody.atRisk)),
    ]) {
      test('a different $field is a different reminder', () {
        expect(other(), isNot(reminder));
      });
    }
  });

  group('fingerprint', () {
    test('is equal for equal reminders', () {
      expect(copy().fingerprint, reminder.fingerprint);
    });

    test('is 8 hex digits', () {
      expect(reminder.fingerprint, matches(RegExp(r'^[0-9a-f]{8}$')));
    });

    for (final (field, other) in [
      ('time', () => copy(time: const LocalTime(7, 30))),
      ('title', () => copy(title: 'Ler 10 páginas')),
      ('body', () => copy(body: ReminderBody.atRisk)),
    ]) {
      test('changes when the $field changes', () {
        expect(other().fingerprint, isNot(reminder.fingerprint));
      });
    }
  });

  test('payload carries habit id, date and fingerprint', () {
    expect(
      reminder.payload,
      ReminderPayload(
        habitId: 'h1',
        date: LocalDate(2026, 11, 4),
        fingerprint: reminder.fingerprint,
      ),
    );
  });
}
