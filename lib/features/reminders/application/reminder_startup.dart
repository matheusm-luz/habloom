import 'package:habloom/features/reminders/application/reminder_actions.dart';
import 'package:habloom/features/reminders/application/reminder_background.dart';
import 'package:habloom/features/reminders/application/reminder_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'reminder_startup.g.dart';

/// Starts the notification plugin in the app: registers the response
/// handlers, (re)creates the channel in the device language and, on a cold
/// start from a notification, handles that tap. The app watches it.
///
/// Resolves to whether a notification launched the app, so the launch route
/// never shows the onboarding then (spec 008).
@Riverpod(keepAlive: true)
Future<bool> reminderStartup(Ref ref) async {
  final scheduler = ref.watch(localNotificationsSchedulerProvider);
  final actions = ref.read(reminderActionsProvider.notifier);

  await scheduler.initialize(
    onResponse: (response) => actions.handleResponse(
      actionId: response.actionId,
      payload: response.payload,
    ),
    onBackgroundResponse: notificationTapBackground,
  );

  final launch = await scheduler.launchDetails();
  if (launch case final launch? when launch.didNotificationLaunchApp) {
    if (launch.notificationResponse case final response?) {
      await actions.handleResponse(
        actionId: response.actionId,
        payload: response.payload,
      );
    }
    return true;
  }
  return false;
}
