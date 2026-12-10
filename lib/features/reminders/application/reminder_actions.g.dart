// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app listens here to go to Today after a notification body tap.

@ProviderFor(openTodayRequests)
final openTodayRequestsProvider = OpenTodayRequestsProvider._();

/// The app listens here to go to Today after a notification body tap.

final class OpenTodayRequestsProvider
    extends
        $FunctionalProvider<
          OpenTodayRequests,
          OpenTodayRequests,
          OpenTodayRequests
        >
    with $Provider<OpenTodayRequests> {
  /// The app listens here to go to Today after a notification body tap.
  OpenTodayRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openTodayRequestsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openTodayRequestsHash();

  @$internal
  @override
  $ProviderElement<OpenTodayRequests> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OpenTodayRequests create(Ref ref) {
    return openTodayRequests(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpenTodayRequests value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpenTodayRequests>(value),
    );
  }
}

String _$openTodayRequestsHash() => r'9f72648ae57f60e3f42ab85f754fbfa198f18a28';

/// What happens when the user acts on a reminder notification.

@ProviderFor(ReminderActions)
final reminderActionsProvider = ReminderActionsProvider._();

/// What happens when the user acts on a reminder notification.
final class ReminderActionsProvider
    extends $NotifierProvider<ReminderActions, void> {
  /// What happens when the user acts on a reminder notification.
  ReminderActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderActionsHash();

  @$internal
  @override
  ReminderActions create() => ReminderActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$reminderActionsHash() => r'3e8dbc8653a3cd703a84f11b2b480d99a8ba0650';

/// What happens when the user acts on a reminder notification.

abstract class _$ReminderActions extends $Notifier<void> {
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
