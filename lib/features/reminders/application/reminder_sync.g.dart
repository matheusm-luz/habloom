// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_sync.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps the OS notifications equal to the planned reminders.
///
/// Reconciles after every change of the habits, the check-ins or the date,
/// which covers save, archive, restore, delete and check-ins from any
/// screen. On each app resume it first refreshes `tz.local`, so reminders
/// follow a time zone change (AC12). Kept alive while the app watches it.

@ProviderFor(ReminderSync)
final reminderSyncProvider = ReminderSyncProvider._();

/// Keeps the OS notifications equal to the planned reminders.
///
/// Reconciles after every change of the habits, the check-ins or the date,
/// which covers save, archive, restore, delete and check-ins from any
/// screen. On each app resume it first refreshes `tz.local`, so reminders
/// follow a time zone change (AC12). Kept alive while the app watches it.
final class ReminderSyncProvider extends $NotifierProvider<ReminderSync, void> {
  /// Keeps the OS notifications equal to the planned reminders.
  ///
  /// Reconciles after every change of the habits, the check-ins or the date,
  /// which covers save, archive, restore, delete and check-ins from any
  /// screen. On each app resume it first refreshes `tz.local`, so reminders
  /// follow a time zone change (AC12). Kept alive while the app watches it.
  ReminderSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderSyncHash();

  @$internal
  @override
  ReminderSync create() => ReminderSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$reminderSyncHash() => r'58e4506ad06abb5fb8cc7dd239df4ed2dc35e88d';

/// Keeps the OS notifications equal to the planned reminders.
///
/// Reconciles after every change of the habits, the check-ins or the date,
/// which covers save, archive, restore, delete and check-ins from any
/// screen. On each app resume it first refreshes `tz.local`, so reminders
/// follow a time zone change (AC12). Kept alive while the app watches it.

abstract class _$ReminderSync extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
