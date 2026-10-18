// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Habit commands used from Today and the habit form.

@ProviderFor(HabitActions)
final habitActionsProvider = HabitActionsProvider._();

/// Habit commands used from Today and the habit form.
final class HabitActionsProvider extends $NotifierProvider<HabitActions, void> {
  /// Habit commands used from Today and the habit form.
  HabitActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitActionsHash();

  @$internal
  @override
  HabitActions create() => HabitActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$habitActionsHash() => r'180f45211e504194c7fdec7270cb1e2c3d50a5b9';

/// Habit commands used from Today and the habit form.

abstract class _$HabitActions extends $Notifier<void> {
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
