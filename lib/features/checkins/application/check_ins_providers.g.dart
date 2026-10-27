// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_ins_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The live check-ins of every habit.

@ProviderFor(checkIns)
final checkInsProvider = CheckInsProvider._();

/// The live check-ins of every habit.

final class CheckInsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          List<CheckIn>,
          Stream<List<CheckIn>>
        >
    with $FutureModifier<List<CheckIn>>, $StreamProvider<List<CheckIn>> {
  /// The live check-ins of every habit.
  CheckInsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkInsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkInsHash();

  @$internal
  @override
  $StreamProviderElement<List<CheckIn>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CheckIn>> create(Ref ref) {
    return checkIns(ref);
  }
}

String _$checkInsHash() => r'09e503f3774afd2be228d5e712dc7d211ee40b0e';

/// The completed dates of each habit, keyed by habit id.

@ProviderFor(completedDates)
final completedDatesProvider = CompletedDatesProvider._();

/// The completed dates of each habit, keyed by habit id.

final class CompletedDatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, Set<LocalDate>>>,
          Map<String, Set<LocalDate>>,
          FutureOr<Map<String, Set<LocalDate>>>
        >
    with
        $FutureModifier<Map<String, Set<LocalDate>>>,
        $FutureProvider<Map<String, Set<LocalDate>>> {
  /// The completed dates of each habit, keyed by habit id.
  CompletedDatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'completedDatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$completedDatesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, Set<LocalDate>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, Set<LocalDate>>> create(Ref ref) {
    return completedDates(ref);
  }
}

String _$completedDatesHash() => r'f2c99b82398815185523737315490487ea60797c';
