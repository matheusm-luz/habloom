// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_ins_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The live check-ins of every habit.
///
/// Kept alive: the reminder sync (kept alive) follows the check-ins for the
/// whole session, so they never go idle anyway.

@ProviderFor(checkIns)
final checkInsProvider = CheckInsProvider._();

/// The live check-ins of every habit.
///
/// Kept alive: the reminder sync (kept alive) follows the check-ins for the
/// whole session, so they never go idle anyway.

final class CheckInsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CheckIn>>,
          List<CheckIn>,
          Stream<List<CheckIn>>
        >
    with $FutureModifier<List<CheckIn>>, $StreamProvider<List<CheckIn>> {
  /// The live check-ins of every habit.
  ///
  /// Kept alive: the reminder sync (kept alive) follows the check-ins for the
  /// whole session, so they never go idle anyway.
  CheckInsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkInsProvider',
        isAutoDispose: false,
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

String _$checkInsHash() => r'99a70691832297309ee6418a87928d76f21f947d';

/// The completed dates of each habit, keyed by habit id. Kept alive, like
/// [checkIns].

@ProviderFor(completedDates)
final completedDatesProvider = CompletedDatesProvider._();

/// The completed dates of each habit, keyed by habit id. Kept alive, like
/// [checkIns].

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
  /// The completed dates of each habit, keyed by habit id. Kept alive, like
  /// [checkIns].
  CompletedDatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'completedDatesProvider',
        isAutoDispose: false,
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

String _$completedDatesHash() => r'01ac4f2ce684ffeb35908b33f7d6baba175716f0';
