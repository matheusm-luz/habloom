/// Whether the app may show notifications.
enum NotificationAccess {
  granted,

  /// Not allowed, but the system permission dialog can still be shown.
  denied,

  /// Permanently denied, or notifications turned off for the app: only the
  /// system settings can allow them.
  blocked,
}

/// Reads and requests the notification permission.
abstract interface class NotificationAccessGateway {
  /// The current state, without asking the user.
  Future<NotificationAccess> current();

  /// Shows the system permission dialog when it can, and returns the state
  /// after it.
  Future<NotificationAccess> request();

  /// Opens the app's notification settings.
  Future<void> openSettings();

  /// Whether the OS has a runtime notification permission that the app can
  /// ask for (Android 13+). Before it, notifications are on unless turned off
  /// in the settings, and there is no dialog to show.
  Future<bool> hasRuntimePermission();
}
