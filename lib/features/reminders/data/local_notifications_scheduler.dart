import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/reminders/data/notification_copy.dart';
import 'package:habloom/features/reminders/data/reminder_payload.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/features/reminders/domain/reminder_reconciliation.dart';
import 'package:habloom/features/reminders/domain/reminder_scheduler.dart';
import 'package:timezone/timezone.dart' as tz;

/// Reads the device's IANA time zone id, e.g. `America/Sao_Paulo`.
typedef DeviceZoneReader = Future<String> Function();

Future<String> _deviceZone() async =>
    (await FlutterTimezone.getLocalTimezone()).identifier;

/// [ReminderScheduler] on `flutter_local_notifications`: one-shot, inexact
/// notifications at a local wall-clock time, in the "Lembretes de hábitos"
/// channel, with a "Marcar como feito" action.
///
/// Call `tz.initializeTimeZones()` before using it.
final class LocalNotificationsScheduler implements ReminderScheduler {
  new({
    FlutterLocalNotificationsPlugin? plugin,
    this._copy = NotificationCopy.new,
    this._readDeviceZone = _deviceZone,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'habit_reminders';
  static const String markDoneActionId = 'mark_done';

  /// The monochrome drawable in `android/app/src/main/res/drawable/`.
  static const String smallIcon = 'ic_stat_habloom';

  final FlutterLocalNotificationsPlugin _plugin;
  final NotificationCopy Function() _copy;
  final DeviceZoneReader _readDeviceZone;

  /// Registers the response handlers and (re)creates the channel, so its
  /// name follows the device language. [onBackgroundResponse] must be a
  /// top-level `@pragma('vm:entry-point')` function.
  Future<void> initialize({
    required DidReceiveNotificationResponseCallback onResponse,
    required DidReceiveBackgroundNotificationResponseCallback
    onBackgroundResponse,
  }) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(smallIcon),
      ),
      onDidReceiveNotificationResponse: onResponse,
      onDidReceiveBackgroundNotificationResponse: onBackgroundResponse,
    );
    final copy = _copy();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            channelId,
            copy.channelName,
            description: copy.channelDescription,
          ),
        );
  }

  /// The details of a launch from a notification tap, or `null`.
  Future<NotificationAppLaunchDetails?> launchDetails() =>
      _plugin.getNotificationAppLaunchDetails();

  /// Sets `tz.local` to the device's time zone. Returns whether it changed;
  /// an unknown zone id keeps the current one.
  Future<bool> refreshLocalTimeZone() async {
    final String zoneId;
    try {
      zoneId = await _readDeviceZone();
    } on Exception {
      return false;
    }
    if (zoneId == tz.local.name) return false;
    try {
      tz.setLocalLocation(tz.getLocation(zoneId));
    } on tz.LocationNotFoundException {
      return false;
    }
    return true;
  }

  @override
  Future<void> schedule(PlannedReminder reminder, int id) async {
    final copy = _copy();
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: scheduledInstant(reminder.date, reminder.time),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          copy.channelName,
          channelDescription: copy.channelDescription,
          icon: smallIcon,
          actions: [
            // The defaults (no UI, dismiss on tap) record the check-in
            // without opening the app (AC7).
            AndroidNotificationAction(markDoneActionId, copy.markDoneAction),
          ],
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: copy.title(reminder),
      body: copy.body(reminder),
      payload: ReminderPayloadCodec.encode(
        reminder.payload,
        zone: tz.local.name,
      ),
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  /// Pending notifications. One scheduled in a time zone other than
  /// `tz.local` gets a `null` payload, so it is cancelled and rescheduled at
  /// the new wall-clock time (AC12).
  @override
  Future<List<ScheduledReminderRef>> pending() async => [
    for (final request in await _plugin.pendingNotificationRequests())
      ReminderPayloadCodec.toRef(
        request.id,
        request.payload,
        currentZone: tz.local.name,
      ),
  ];

  @override
  Future<List<ScheduledReminderRef>> shown() async => [
    for (final notification in await _plugin.getActiveNotifications())
      if (notification.id case final id?
          when notification.channelId == channelId)
        ReminderPayloadCodec.toRef(id, notification.payload),
  ];

  /// [time] on [date] in `tz.local`. A wall time that does not exist (a DST
  /// gap) moves forward, never earlier.
  static tz.TZDateTime scheduledInstant(LocalDate date, LocalTime time) {
    final instant = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final wanted = DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final got = DateTime.utc(
      instant.year,
      instant.month,
      instant.day,
      instant.hour,
      instant.minute,
    );
    return got.isBefore(wanted) ? instant.add(wanted.difference(got)) : instant;
  }
}
