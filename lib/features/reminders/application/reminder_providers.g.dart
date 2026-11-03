// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The plugin-backed scheduler, with the platform calls beyond
/// [ReminderScheduler] (initialisation, launch details, time zone).

@ProviderFor(localNotificationsScheduler)
final localNotificationsSchedulerProvider =
    LocalNotificationsSchedulerProvider._();

/// The plugin-backed scheduler, with the platform calls beyond
/// [ReminderScheduler] (initialisation, launch details, time zone).

final class LocalNotificationsSchedulerProvider
    extends
        $FunctionalProvider<
          LocalNotificationsScheduler,
          LocalNotificationsScheduler,
          LocalNotificationsScheduler
        >
    with $Provider<LocalNotificationsScheduler> {
  /// The plugin-backed scheduler, with the platform calls beyond
  /// [ReminderScheduler] (initialisation, launch details, time zone).
  LocalNotificationsSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localNotificationsSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localNotificationsSchedulerHash();

  @$internal
  @override
  $ProviderElement<LocalNotificationsScheduler> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocalNotificationsScheduler create(Ref ref) {
    return localNotificationsScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalNotificationsScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalNotificationsScheduler>(value),
    );
  }
}

String _$localNotificationsSchedulerHash() =>
    r'a3383d5abcf2f0224ff0abbdf8556083f844ed92';

/// The OS notifications. Tests override it with a `FakeReminderScheduler`.

@ProviderFor(reminderScheduler)
final reminderSchedulerProvider = ReminderSchedulerProvider._();

/// The OS notifications. Tests override it with a `FakeReminderScheduler`.

final class ReminderSchedulerProvider
    extends
        $FunctionalProvider<
          ReminderScheduler,
          ReminderScheduler,
          ReminderScheduler
        >
    with $Provider<ReminderScheduler> {
  /// The OS notifications. Tests override it with a `FakeReminderScheduler`.
  ReminderSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderSchedulerHash();

  @$internal
  @override
  $ProviderElement<ReminderScheduler> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReminderScheduler create(Ref ref) {
    return reminderScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderScheduler>(value),
    );
  }
}

String _$reminderSchedulerHash() => r'0841523634e5871118dd5df2fdee7b814831087e';

/// Sets `tz.local` to the device's time zone and returns whether it
/// changed. Tests override it to count the calls.

@ProviderFor(timeZoneRefresher)
final timeZoneRefresherProvider = TimeZoneRefresherProvider._();

/// Sets `tz.local` to the device's time zone and returns whether it
/// changed. Tests override it to count the calls.

final class TimeZoneRefresherProvider
    extends
        $FunctionalProvider<
          Future<bool> Function(),
          Future<bool> Function(),
          Future<bool> Function()
        >
    with $Provider<Future<bool> Function()> {
  /// Sets `tz.local` to the device's time zone and returns whether it
  /// changed. Tests override it to count the calls.
  TimeZoneRefresherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timeZoneRefresherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timeZoneRefresherHash();

  @$internal
  @override
  $ProviderElement<Future<bool> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<bool> Function() create(Ref ref) {
    return timeZoneRefresher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<bool> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<bool> Function()>(value),
    );
  }
}

String _$timeZoneRefresherHash() => r'd8f5cb22bfd7fe327af0855baffea9f5d98b0721';

/// Done once `tz.local` follows the device, so reminders are never planned
/// in the default UTC zone. A failure keeps the current zone.

@ProviderFor(localTimeZone)
final localTimeZoneProvider = LocalTimeZoneProvider._();

/// Done once `tz.local` follows the device, so reminders are never planned
/// in the default UTC zone. A failure keeps the current zone.

final class LocalTimeZoneProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Done once `tz.local` follows the device, so reminders are never planned
  /// in the default UTC zone. A failure keeps the current zone.
  LocalTimeZoneProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localTimeZoneProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localTimeZoneHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return localTimeZone(ref);
  }
}

String _$localTimeZoneHash() => r'1843c8ffb040f45a56645177adff089648036e29';

/// The notification permission. Tests override it with a
/// `FakeNotificationAccessGateway`.

@ProviderFor(notificationAccessGateway)
final notificationAccessGatewayProvider = NotificationAccessGatewayProvider._();

/// The notification permission. Tests override it with a
/// `FakeNotificationAccessGateway`.

final class NotificationAccessGatewayProvider
    extends
        $FunctionalProvider<
          NotificationAccessGateway,
          NotificationAccessGateway,
          NotificationAccessGateway
        >
    with $Provider<NotificationAccessGateway> {
  /// The notification permission. Tests override it with a
  /// `FakeNotificationAccessGateway`.
  NotificationAccessGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationAccessGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationAccessGatewayHash();

  @$internal
  @override
  $ProviderElement<NotificationAccessGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationAccessGateway create(Ref ref) {
    return notificationAccessGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationAccessGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationAccessGateway>(value),
    );
  }
}

String _$notificationAccessGatewayHash() =>
    r'34c7734d9b115129fbd16c74efa3bce7c868e5a6';
