import 'dart:convert';
import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/data/local_notifications_scheduler.dart';
import 'package:habloom/features/reminders/data/notification_copy.dart';
import 'package:habloom/features/reminders/data/reminder_payload.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../helpers/fake_notifications_plugin.dart';

void main() {
  late FakeNotificationsPlugin plugin;
  late LocalNotificationsScheduler scheduler;
  var deviceZone = 'America/Sao_Paulo';

  setUpAll(tz_data.initializeTimeZones);

  setUp(() {
    deviceZone = 'America/Sao_Paulo';
    tz.setLocalLocation(tz.getLocation(deviceZone));
    plugin = FakeNotificationsPlugin();
    scheduler = LocalNotificationsScheduler(
      plugin: plugin,
      copy: () => NotificationCopy(locale: const Locale('pt', 'BR')),
      readDeviceZone: () async => deviceZone,
    );
  });

  PlannedReminder reminder({
    LocalDate? date,
    LocalTime time = LocalTime.defaultReminder,
    ReminderBody body = ReminderBody.normal,
  }) => PlannedReminder(
    habitId: 'h1',
    date: date ?? LocalDate(2026, 11, 4),
    time: time,
    title: 'Caminhar 15 minutos',
    body: body,
  );

  group('schedule (AC7, AC13)', () {
    test(
      'schedules one inexact notification with the copy and payload',
      () async {
        final planned = reminder(body: ReminderBody.atRisk);
        await scheduler.schedule(planned, 42);

        final call = plugin.scheduled.single;
        expect(call.id, 42);
        expect(call.mode, AndroidScheduleMode.inexactAllowWhileIdle);
        expect(call.title, 'Caminhar 15 minutos');
        expect(
          call.body,
          'Sua sequência está em risco. Um check-in hoje salva ela.',
        );
        expect(
          ReminderPayloadCodec.decode(
            call.payload,
            currentZone: 'America/Sao_Paulo',
          ),
          planned.payload,
        );
        expect(jsonDecode(call.payload!), containsPair('zone', deviceZone));
      },
    );

    test('uses the reminders channel, the small icon and one action', () async {
      await scheduler.schedule(reminder(), 1);

      final android = plugin.scheduled.single.details.android!;
      expect(android.channelId, LocalNotificationsScheduler.channelId);
      expect(android.channelName, 'Lembretes de hábitos');
      expect(
        android.channelDescription,
        'Avisos no horário que você escolheu para cada hábito.',
      );
      expect(android.icon, 'ic_stat_habloom');
      final action = android.actions!.single;
      expect(action.id, 'mark_done');
      expect(action.title, 'Marcar como feito');
      expect(action.showsUserInterface, isFalse);
      expect(action.cancelNotification, isTrue);
    });

    test('the normal body', () async {
      await scheduler.schedule(reminder(), 1);
      expect(plugin.scheduled.single.body, 'Hora de cuidar do seu hábito.');
    });
  });

  group('wall-clock time (AC12)', () {
    test('is 08:00 on the date in tz.local', () async {
      await scheduler.schedule(reminder(), 1);
      final at = plugin.scheduled.single.scheduledDate;
      expect(at.location.name, 'America/Sao_Paulo');
      expect(
        (at.year, at.month, at.day, at.hour, at.minute),
        (2026, 11, 4, 8, 0),
      );
    });

    test('is still 08:00 after the time zone changes', () async {
      tz.setLocalLocation(tz.getLocation('Europe/Lisbon'));
      await scheduler.schedule(reminder(), 1);
      final at = plugin.scheduled.single.scheduledDate;
      expect(at.location.name, 'Europe/Lisbon');
      expect((at.hour, at.minute), (8, 0));
    });

    test('a time in a DST gap is never earlier than the wall time', () async {
      // 2027-03-14 02:00 → 03:00 in New York: 02:30 does not exist.
      tz.setLocalLocation(tz.getLocation('America/New_York'));
      await scheduler.schedule(
        reminder(date: LocalDate(2027, 3, 14), time: const LocalTime(2, 30)),
        1,
      );
      final at = plugin.scheduled.single.scheduledDate;
      expect(at.day, 14);
      expect(at.hour * 60 + at.minute, greaterThanOrEqualTo(2 * 60 + 30));
      // The earliest instant that is not before 02:30 local.
      expect(at.isBefore(tz.TZDateTime(at.location, 2027, 3, 14, 3)), isFalse);
    });
  });

  group('pending / shown', () {
    final planned = reminder();

    String payloadIn(String zone) =>
        ReminderPayloadCodec.encode(planned.payload, zone: zone);

    test('pending maps requests to refs', () async {
      plugin.pending = [
        PendingNotificationRequest(1, 't', 'b', payloadIn(deviceZone)),
        const PendingNotificationRequest(2, 't', 'b', 'garbage'),
        const PendingNotificationRequest(3, 't', 'b', null),
      ];
      expect(await scheduler.pending(), [
        ScheduledReminderRef(id: 1, payload: planned.payload),
        const ScheduledReminderRef(id: 2, payload: null),
        const ScheduledReminderRef(id: 3, payload: null),
      ]);
    });

    test('a pending one scheduled in another zone has no payload', () async {
      plugin.pending = [
        PendingNotificationRequest(1, 't', 'b', payloadIn('Europe/Lisbon')),
      ];
      expect(await scheduler.pending(), [
        const ScheduledReminderRef(id: 1, payload: null),
      ]);
    });

    test('shown maps active reminders and keeps their payload', () async {
      plugin.active = [
        ActiveNotification(
          id: 5,
          channelId: LocalNotificationsScheduler.channelId,
          payload: payloadIn('Europe/Lisbon'),
        ),
        const ActiveNotification(
          id: 6,
          channelId: LocalNotificationsScheduler.channelId,
        ),
        const ActiveNotification(id: 7, channelId: 'other'),
        const ActiveNotification(
          channelId: LocalNotificationsScheduler.channelId,
        ),
      ];
      expect(await scheduler.shown(), [
        ScheduledReminderRef(id: 5, payload: planned.payload),
        const ScheduledReminderRef(id: 6, payload: null),
      ]);
    });

    test('cancel cancels the id', () async {
      await scheduler.cancel(9);
      expect(plugin.cancelled, [9]);
    });
  });

  group('initialize', () {
    @pragma('vm:entry-point')
    void background(NotificationResponse response) {}

    test('creates the channel and registers both handlers', () async {
      void foreground(NotificationResponse response) {}
      await scheduler.initialize(
        onResponse: foreground,
        onBackgroundResponse: background,
      );

      expect(plugin.initSettings!.android!.defaultIcon, 'ic_stat_habloom');
      expect(plugin.onResponse, foreground);
      expect(plugin.onBackgroundResponse, background);
      final channel = plugin.android.channels.single;
      expect(channel.id, LocalNotificationsScheduler.channelId);
      expect(channel.name, 'Lembretes de hábitos');
      expect(
        channel.description,
        'Avisos no horário que você escolheu para cada hábito.',
      );
    });
  });

  group('refreshLocalTimeZone', () {
    test('sets tz.local from the device and reports a change', () async {
      deviceZone = 'Europe/Lisbon';
      expect(await scheduler.refreshLocalTimeZone(), isTrue);
      expect(tz.local.name, 'Europe/Lisbon');
      expect(await scheduler.refreshLocalTimeZone(), isFalse);
    });

    test('keeps tz.local when the device zone is unknown', () async {
      deviceZone = 'Mars/Olympus_Mons';
      expect(await scheduler.refreshLocalTimeZone(), isFalse);
      expect(tz.local.name, 'America/Sao_Paulo');
    });
  });
}
