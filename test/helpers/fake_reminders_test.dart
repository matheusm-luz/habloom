import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';

import 'fake_reminders.dart';

void main() {
  PlannedReminder reminder(int day) => PlannedReminder(
    habitId: 'h1',
    date: LocalDate(2026, 11, day),
    time: LocalTime.defaultReminder,
    title: 'Ler',
    body: ReminderBody.normal,
  );

  group('FakeReminderScheduler', () {
    test('schedule adds a pending reminder and logs the call', () async {
      final scheduler = FakeReminderScheduler();
      await scheduler.schedule(reminder(4), 1);
      expect(await scheduler.pending(), [
        ScheduledReminderRef(id: 1, payload: reminder(4).payload),
      ]);
      expect(await scheduler.shown(), isEmpty);
      expect(scheduler.calls, [ScheduleCall(1, reminder(4))]);
    });

    test('deliver moves a pending reminder to the tray', () async {
      final scheduler = FakeReminderScheduler();
      await scheduler.schedule(reminder(4), 1);
      scheduler.deliver(1);
      expect(await scheduler.pending(), isEmpty);
      expect(await scheduler.shown(), [
        ScheduledReminderRef(id: 1, payload: reminder(4).payload),
      ]);
      expect(() => scheduler.deliver(1), throwsStateError);
    });

    test('cancel removes pending and shown reminders', () async {
      final scheduler = FakeReminderScheduler();
      await scheduler.schedule(reminder(4), 1);
      await scheduler.schedule(reminder(5), 2);
      scheduler.deliver(1);
      await scheduler.cancel(1);
      await scheduler.cancel(2);
      expect(await scheduler.pending(), isEmpty);
      expect(await scheduler.shown(), isEmpty);
      expect(scheduler.cancelCalls, [const CancelCall(1), const CancelCall(2)]);
    });

    test('pendingReminders are sorted by date', () async {
      final scheduler = FakeReminderScheduler();
      await scheduler.schedule(reminder(6), 1);
      await scheduler.schedule(reminder(4), 2);
      expect(scheduler.pendingReminders, [reminder(4), reminder(6)]);
    });
  });

  group('FakeNotificationAccessGateway', () {
    test('is granted by default and reports the state set', () async {
      final gateway = FakeNotificationAccessGateway();
      expect(await gateway.current(), NotificationAccess.granted);
      gateway.state = NotificationAccess.blocked;
      expect(await gateway.current(), NotificationAccess.blocked);
    });

    test('request counts calls and applies the scripted result', () async {
      final gateway = FakeNotificationAccessGateway(
        state: NotificationAccess.denied,
      );
      expect(await gateway.request(), NotificationAccess.denied);
      gateway.requestResult = NotificationAccess.blocked;
      expect(await gateway.request(), NotificationAccess.blocked);
      expect(await gateway.current(), NotificationAccess.blocked);
      expect(gateway.requestCount, 2);
    });

    test('hasRuntimePermission is true by default and settable', () async {
      final gateway = FakeNotificationAccessGateway();
      expect(await gateway.hasRuntimePermission(), isTrue);
      gateway.runtimePermission = false;
      expect(await gateway.hasRuntimePermission(), isFalse);
    });

    test('request throws the scripted error and still counts', () async {
      final gateway = FakeNotificationAccessGateway()
        ..requestError = Exception('boom');
      await expectLater(gateway.request(), throwsException);
      expect(gateway.requestCount, 1);
    });

    test('openSettings counts calls', () async {
      final gateway = FakeNotificationAccessGateway();
      await gateway.openSettings();
      expect(gateway.openSettingsCount, 1);
    });
  });
}
