// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Check-in commands. Kept alive so an awaited write is not cut short by
/// disposal.

@ProviderFor(CheckInActions)
final checkInActionsProvider = CheckInActionsProvider._();

/// Check-in commands. Kept alive so an awaited write is not cut short by
/// disposal.
final class CheckInActionsProvider
    extends $NotifierProvider<CheckInActions, void> {
  /// Check-in commands. Kept alive so an awaited write is not cut short by
  /// disposal.
  CheckInActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkInActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkInActionsHash();

  @$internal
  @override
  CheckInActions create() => CheckInActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$checkInActionsHash() => r'3315f449912dcd5b31e62ea218a8ce6f9d0e5f01';

/// Check-in commands. Kept alive so an awaited write is not cut short by
/// disposal.

abstract class _$CheckInActions extends $Notifier<void> {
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
