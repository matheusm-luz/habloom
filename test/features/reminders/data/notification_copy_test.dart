import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/data/notification_copy.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';

void main() {
  PlannedReminder reminder(ReminderBody body) => PlannedReminder(
    habitId: 'h1',
    date: LocalDate(2026, 11, 4),
    time: LocalTime.defaultReminder,
    title: 'Caminhar 15 minutos',
    body: body,
  );

  for (final locale in [const Locale('pt', 'BR'), const Locale('fr', 'FR')]) {
    test('$locale uses the pt-BR copy', () {
      final copy = NotificationCopy(locale: locale);
      expect(copy.title(reminder(ReminderBody.normal)), 'Caminhar 15 minutos');
      expect(
        copy.body(reminder(ReminderBody.normal)),
        'Hora de cuidar do seu hábito.',
      );
      expect(
        copy.body(reminder(ReminderBody.atRisk)),
        'Sua sequência está em risco. Um check-in hoje salva ela.',
      );
      expect(copy.markDoneAction, 'Marcar como feito');
      expect(copy.channelName, 'Lembretes de hábitos');
      expect(
        copy.channelDescription,
        'Avisos no horário que você escolheu para cada hábito.',
      );
    });
  }

  test('en_US uses the en-US copy', () {
    final copy = NotificationCopy(locale: const Locale('en', 'US'));
    expect(copy.title(reminder(ReminderBody.normal)), 'Caminhar 15 minutos');
    expect(
      copy.body(reminder(ReminderBody.normal)),
      'Time to tend to your habit.',
    );
    expect(
      copy.body(reminder(ReminderBody.atRisk)),
      'Your streak is at risk. A check-in today saves it.',
    );
    expect(copy.markDoneAction, 'Mark as done');
    expect(copy.channelName, 'Habit reminders');
    expect(
      copy.channelDescription,
      'Alerts at the time you chose for each habit.',
    );
  });

  testWidgets('defaults to the device locale', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    expect(NotificationCopy().markDoneAction, 'Mark as done');
  });
}
