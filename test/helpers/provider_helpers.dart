import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/backup/domain/background_runner.dart';
import 'package:habloom/features/backup/domain/backup_files.dart';
import 'package:habloom/features/reminders/application/reminder_providers.dart';
import 'package:habloom/features/reminders/data/local_notifications_scheduler.dart';
import 'package:habloom/features/reminders/domain/reminder_scheduler.dart';

import 'fake_backup_files.dart';
import 'fake_notifications_plugin.dart';
import 'fake_reminders.dart';

/// Listens to [provider] in [container] until its data matches [test], and
/// returns that data. Fails after [timeout].
Future<T> waitForData<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
  bool Function(T value) test, {
  Duration timeout = const Duration(seconds: 5),
}) {
  final completer = Completer<T>();
  final subscription = container.listen(provider, (_, next) {
    if (next case AsyncData(:final value) when !completer.isCompleted) {
      if (test(value)) completer.complete(value);
    }
  }, fireImmediately: true);
  return completer.future.timeout(timeout).whenComplete(subscription.close);
}

/// Overrides that keep the notification plugin out of tests: [scheduler]
/// and [gateway] default to fresh fakes (access granted), [refreshTimeZone]
/// to a no-op that reports no change, and the plugin startup runs on
/// [plugin] (a fresh [FakeNotificationsPlugin]).
List<Override> fakeReminderOverrides({
  ReminderScheduler? scheduler,
  FakeNotificationAccessGateway? gateway,
  Future<bool> Function()? refreshTimeZone,
  FakeNotificationsPlugin? plugin,
}) => [
  localNotificationsSchedulerProvider.overrideWithValue(
    LocalNotificationsScheduler(plugin: plugin ?? FakeNotificationsPlugin()),
  ),
  reminderSchedulerProvider.overrideWithValue(
    scheduler ?? FakeReminderScheduler(),
  ),
  notificationAccessGatewayProvider.overrideWithValue(
    gateway ?? FakeNotificationAccessGateway(),
  ),
  timeZoneRefresherProvider.overrideWithValue(
    refreshTimeZone ?? () async => false,
  ),
];

/// Overrides that keep the file picker plugin out of tests: the backup
/// pickers are [files] (a fresh [FakeBackupFiles] that cancels a pick).
/// Backup work runs inline unless [run] is given (e.g. `Isolate.run`), so
/// widget tests need no real async for it.
List<Override> fakeBackupOverrides({
  BackupFiles? files,
  BackgroundRunner run = runInline,
}) => [
  backupFilesProvider.overrideWithValue(files ?? FakeBackupFiles()),
  backupRunnerProvider.overrideWithValue(run),
];

/// Pumps the event queue until [condition] holds, so streams and listeners
/// catch up with a write. Fails after [timeout].
Future<void> eventually(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final elapsed = Stopwatch()..start();
  while (!condition()) {
    if (elapsed.elapsed > timeout) {
      throw TimeoutException('Condition not met', timeout);
    }
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}
