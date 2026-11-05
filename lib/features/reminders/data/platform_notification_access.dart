import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';

/// [NotificationAccessGateway] on `flutter_local_notifications`, plus the
/// `app.habloom/notifications` channel in `MainActivity.kt` to tell [denied]
/// from [blocked] (`shouldShowRequestPermissionRationale`).
///
/// A failed platform call maps to [NotificationAccess.blocked]: the hint then
/// offers the settings, which always work.
///
/// [denied]: NotificationAccess.denied
/// [blocked]: NotificationAccess.blocked
final class PlatformNotificationAccess implements NotificationAccessGateway {
  new({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const MethodChannel channel = MethodChannel(
    'app.habloom/notifications',
  );

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<NotificationAccess> current() async {
    try {
      if (await _android?.areNotificationsEnabled() ?? false) {
        return NotificationAccess.granted;
      }
      final canAskAgain = await channel.invokeMethod<bool>('canAskAgain');
      return canAskAgain ?? false
          ? NotificationAccess.denied
          : NotificationAccess.blocked;
    } on PlatformException {
      return NotificationAccess.blocked;
    } on MissingPluginException {
      return NotificationAccess.blocked;
    }
  }

  @override
  Future<NotificationAccess> request() async {
    try {
      await _android?.requestNotificationsPermission();
    } on PlatformException {
      return NotificationAccess.blocked;
    } on MissingPluginException {
      return NotificationAccess.blocked;
    }
    return await current();
  }

  /// `false` when the platform call fails: the Notifications step of the
  /// onboarding is then skipped, the safe side.
  @override
  Future<bool> hasRuntimePermission() async {
    try {
      return await channel.invokeMethod<bool>('hasRuntimePermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      await _plugin.openAppNotificationSettings();
    } on PlatformException {
      // Nothing else can open them; the hint stays.
    } on MissingPluginException {
      // Same: no settings screen to open.
    }
  }
}
