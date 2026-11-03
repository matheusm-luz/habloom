// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

String _$reminderActionsHash() => r'b9d3872a0273edcdc0a26273dce0742d3dac1111';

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
