// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the form draft for a new habit (`habitId == null`) or for editing
/// the habit [habitId], and saves it.

@ProviderFor(HabitEditorController)
final habitEditorControllerProvider = HabitEditorControllerFamily._();

/// Holds the form draft for a new habit (`habitId == null`) or for editing
/// the habit [habitId], and saves it.
final class HabitEditorControllerProvider
    extends $AsyncNotifierProvider<HabitEditorController, HabitEditorState> {
  /// Holds the form draft for a new habit (`habitId == null`) or for editing
  /// the habit [habitId], and saves it.
  HabitEditorControllerProvider._({
    required HabitEditorControllerFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'habitEditorControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitEditorControllerHash();

  @override
  String toString() {
    return r'habitEditorControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  HabitEditorController create() => HabitEditorController();

  @override
  bool operator ==(Object other) {
    return other is HabitEditorControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitEditorControllerHash() =>
    r'0a25e8e5de80d31f50a8ae77b21941915de36659';

/// Holds the form draft for a new habit (`habitId == null`) or for editing
/// the habit [habitId], and saves it.

final class HabitEditorControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          HabitEditorController,
          AsyncValue<HabitEditorState>,
          HabitEditorState,
          FutureOr<HabitEditorState>,
          String?
        > {
  HabitEditorControllerFamily._()
    : super(
        retry: null,
        name: r'habitEditorControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Holds the form draft for a new habit (`habitId == null`) or for editing
  /// the habit [habitId], and saves it.

  HabitEditorControllerProvider call(String? habitId) =>
      HabitEditorControllerProvider._(argument: habitId, from: this);

  @override
  String toString() => r'habitEditorControllerProvider';
}

/// Holds the form draft for a new habit (`habitId == null`) or for editing
/// the habit [habitId], and saves it.

abstract class _$HabitEditorController
    extends $AsyncNotifier<HabitEditorState> {
  late final _$args = ref.$arg as String?;
  String? get habitId => _$args;

  FutureOr<HabitEditorState> build(String? habitId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<HabitEditorState>, HabitEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<HabitEditorState>, HabitEditorState>,
              AsyncValue<HabitEditorState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
