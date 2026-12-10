import 'package:flutter/widgets.dart';
import 'package:habloom/features/reminders/application/reminder_providers.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_access_controller.g.dart';

/// The notification permission as the habit form shows it. Read again when
/// the app returns to the foreground, e.g. from the system settings (AC15).
///
/// Kept alive: the onboarding controller (kept alive) follows it, so it
/// lives for the whole session anyway.
@Riverpod(keepAlive: true)
class NotificationAccessController extends _$NotificationAccessController {
  @override
  Future<NotificationAccess> build() {
    final lifecycle = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(lifecycle.dispose);
    return ref.read(notificationAccessGatewayProvider).current();
  }

  /// Shows the system permission dialog when it can (AC14).
  Future<void> request() async {
    final access = await ref.read(notificationAccessGatewayProvider).request();
    if (ref.mounted) state = AsyncData(access);
  }

  Future<void> openSettings() =>
      ref.read(notificationAccessGatewayProvider).openSettings();

  Future<void> _refresh() async {
    final access = await ref.read(notificationAccessGatewayProvider).current();
    if (ref.mounted) state = AsyncData(access);
  }
}
