import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habloom/features/reminders/application/reminder_actions.dart';
import 'package:habloom/features/reminders/data/local_notifications_scheduler.dart';
import 'package:timezone/data/latest.dart' as tz_data;

/// Handles a notification action in the plugin's background isolate, while
/// the app may be closed (AC7). Must stay a top-level entry point.
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  tz_data.initializeTimeZones();
  await handleBackgroundResponse(response, ProviderContainer.new);
}

/// Runs [response] in a fresh container from [createContainer], which opens
/// the same database as the app, and disposes it afterwards. Only
/// "Marcar como feito" is handled here; a body tap opens the app.
Future<void> handleBackgroundResponse(
  NotificationResponse response,
  ProviderContainer Function() createContainer,
) async {
  if (response.actionId != LocalNotificationsScheduler.markDoneActionId) {
    return;
  }
  final container = createContainer();
  try {
    await container
        .read(reminderActionsProvider.notifier)
        .markDone(response.payload);
  } finally {
    container.dispose();
  }
}
