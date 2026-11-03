import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// A `zonedSchedule` call recorded by [FakeNotificationsPlugin].
typedef ZonedScheduleCall = ({
  int id,
  tz.TZDateTime scheduledDate,
  NotificationDetails details,
  AndroidScheduleMode mode,
  String? title,
  String? body,
  String? payload,
});

/// A [FlutterLocalNotificationsPlugin] that records calls and returns
/// [pending] and [active] as the OS state. Methods the app does not use
/// throw.
final class FakeNotificationsPlugin implements FlutterLocalNotificationsPlugin {
  new({FakeAndroidNotificationsPlugin? android})
    : android = android ?? FakeAndroidNotificationsPlugin();

  final FakeAndroidNotificationsPlugin android;

  final List<ZonedScheduleCall> scheduled = [];
  final List<int> cancelled = [];
  List<PendingNotificationRequest> pending = [];
  List<ActiveNotification> active = [];

  InitializationSettings? initSettings;
  DidReceiveNotificationResponseCallback? onResponse;
  DidReceiveBackgroundNotificationResponseCallback? onBackgroundResponse;
  NotificationAppLaunchDetails? launchDetails;

  /// While set, [getNotificationAppLaunchDetails] waits for it, so a test can
  /// act before a cold-start tap is handled.
  Completer<void>? launchGate;

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    initSettings = settings;
    onResponse = onDidReceiveNotificationResponse;
    onBackgroundResponse = onDidReceiveBackgroundNotificationResponse;
    return true;
  }

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() => android is T ? android as T : null;

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async => scheduled.add((
    id: id,
    scheduledDate: scheduledDate,
    details: notificationDetails,
    mode: androidScheduleMode,
    title: title,
    body: body,
    payload: payload,
  ));

  @override
  Future<void> cancel({required int id, String? tag}) async =>
      cancelled.add(id);

  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => pending;

  @override
  Future<List<ActiveNotification>> getActiveNotifications() async => active;

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async {
    await launchGate?.future;
    return launchDetails;
  }

  @override
  Future<bool?> openAppNotificationSettings() async {
    android.openSettingsCount += 1;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// The Android side of [FakeNotificationsPlugin]: channels and permission.
final class FakeAndroidNotificationsPlugin
    implements AndroidFlutterLocalNotificationsPlugin {
  final List<AndroidNotificationChannel> channels = [];

  /// What [areNotificationsEnabled] returns.
  bool? enabled = true;

  /// What [enabled] becomes after [requestNotificationsPermission]; `null`
  /// keeps it.
  bool? enabledAfterRequest;

  int requestCount = 0;
  int openSettingsCount = 0;

  @override
  Future<void> createNotificationChannel(
    AndroidNotificationChannel notificationChannel,
  ) async => channels.add(notificationChannel);

  @override
  Future<bool?> areNotificationsEnabled() async => enabled;

  @override
  Future<bool?> requestNotificationsPermission() async {
    requestCount += 1;
    return enabled = enabledAfterRequest ?? enabled;
  }

  @override
  Future<bool?> openAppNotificationSettings() async {
    openSettingsCount += 1;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
