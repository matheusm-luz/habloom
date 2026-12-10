// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habits_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every non-deleted habit, active and archived, in the user's order.
///
/// Kept alive: the reminder sync (kept alive) follows the habits for the
/// whole session, so they never go idle anyway.

@ProviderFor(habits)
final habitsProvider = HabitsProvider._();

/// Every non-deleted habit, active and archived, in the user's order.
///
/// Kept alive: the reminder sync (kept alive) follows the habits for the
/// whole session, so they never go idle anyway.

final class HabitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Habit>>,
          List<Habit>,
          Stream<List<Habit>>
        >
    with $FutureModifier<List<Habit>>, $StreamProvider<List<Habit>> {
  /// Every non-deleted habit, active and archived, in the user's order.
  ///
  /// Kept alive: the reminder sync (kept alive) follows the habits for the
  /// whole session, so they never go idle anyway.
  HabitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitsHash();

  @$internal
  @override
  $StreamProviderElement<List<Habit>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Habit>> create(Ref ref) {
    return habits(ref);
  }
}

String _$habitsHash() => r'3152e5f0ddcd32ea033734f60d40d2e56eebbeaa';

/// The habits split for today. Re-evaluated when the habits or the date
/// change; while it refreshes, the previous value stays available.

@ProviderFor(todaySections)
final todaySectionsProvider = TodaySectionsProvider._();

/// The habits split for today. Re-evaluated when the habits or the date
/// change; while it refreshes, the previous value stays available.

final class TodaySectionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TodaySections>,
          TodaySections,
          FutureOr<TodaySections>
        >
    with $FutureModifier<TodaySections>, $FutureProvider<TodaySections> {
  /// The habits split for today. Re-evaluated when the habits or the date
  /// change; while it refreshes, the previous value stays available.
  TodaySectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todaySectionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todaySectionsHash();

  @$internal
  @override
  $FutureProviderElement<TodaySections> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TodaySections> create(Ref ref) {
    return todaySections(ref);
  }
}

String _$todaySectionsHash() => r'3f71b84c605d443ba663c83971e4ec6af65fec3c';

/// Today's sections with each scheduled habit's check-in state and streak,
/// and the day's progress. Re-evaluated when habits, check-ins or the date
/// change; while it refreshes, the previous value stays available.

@ProviderFor(todayBoard)
final todayBoardProvider = TodayBoardProvider._();

/// Today's sections with each scheduled habit's check-in state and streak,
/// and the day's progress. Re-evaluated when habits, check-ins or the date
/// change; while it refreshes, the previous value stays available.

final class TodayBoardProvider
    extends
        $FunctionalProvider<
          AsyncValue<TodayBoard>,
          TodayBoard,
          FutureOr<TodayBoard>
        >
    with $FutureModifier<TodayBoard>, $FutureProvider<TodayBoard> {
  /// Today's sections with each scheduled habit's check-in state and streak,
  /// and the day's progress. Re-evaluated when habits, check-ins or the date
  /// change; while it refreshes, the previous value stays available.
  TodayBoardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayBoardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayBoardHash();

  @$internal
  @override
  $FutureProviderElement<TodayBoard> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<TodayBoard> create(Ref ref) {
    return todayBoard(ref);
  }
}

String _$todayBoardHash() => r'dce1cf14e2d5e8c673a130430634904fd8eabdc1';

/// The part of the day for the greeting, re-emitted at each boundary
/// (05:00, 12:00, 18:00, 00:00).

@ProviderFor(dayPart)
final dayPartProvider = DayPartProvider._();

/// The part of the day for the greeting, re-emitted at each boundary
/// (05:00, 12:00, 18:00, 00:00).

final class DayPartProvider
    extends $FunctionalProvider<AsyncValue<DayPart>, DayPart, Stream<DayPart>>
    with $FutureModifier<DayPart>, $StreamProvider<DayPart> {
  /// The part of the day for the greeting, re-emitted at each boundary
  /// (05:00, 12:00, 18:00, 00:00).
  DayPartProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dayPartProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dayPartHash();

  @$internal
  @override
  $StreamProviderElement<DayPart> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DayPart> create(Ref ref) {
    return dayPart(ref);
  }
}

String _$dayPartHash() => r'02029564cfd419366cb9414f861a6431e6ddb150';

/// The habit with [id], or `null` once it is deleted or if it never existed.

@ProviderFor(habit)
final habitProvider = HabitFamily._();

/// The habit with [id], or `null` once it is deleted or if it never existed.

final class HabitProvider
    extends $FunctionalProvider<AsyncValue<Habit?>, Habit?, Stream<Habit?>>
    with $FutureModifier<Habit?>, $StreamProvider<Habit?> {
  /// The habit with [id], or `null` once it is deleted or if it never existed.
  HabitProvider._({
    required HabitFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'habitProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitHash();

  @override
  String toString() {
    return r'habitProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Habit?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Habit?> create(Ref ref) {
    final argument = this.argument as String;
    return habit(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitHash() => r'ffff69657c647df27e68e9dfbe5da1441323ed57';

/// The habit with [id], or `null` once it is deleted or if it never existed.

final class HabitFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Habit?>, String> {
  HabitFamily._()
    : super(
        retry: null,
        name: r'habitProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The habit with [id], or `null` once it is deleted or if it never existed.

  HabitProvider call(String id) => HabitProvider._(argument: id, from: this);

  @override
  String toString() => r'habitProvider';
}

/// The Habit detail of [id] for today, or `null` once the habit is deleted
/// or if it never existed. Re-evaluated when the habit, check-ins or the date
/// change; while it refreshes, the previous value stays available.

@ProviderFor(habitDetail)
final habitDetailProvider = HabitDetailFamily._();

/// The Habit detail of [id] for today, or `null` once the habit is deleted
/// or if it never existed. Re-evaluated when the habit, check-ins or the date
/// change; while it refreshes, the previous value stays available.

final class HabitDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<HabitDetail?>,
          HabitDetail?,
          FutureOr<HabitDetail?>
        >
    with $FutureModifier<HabitDetail?>, $FutureProvider<HabitDetail?> {
  /// The Habit detail of [id] for today, or `null` once the habit is deleted
  /// or if it never existed. Re-evaluated when the habit, check-ins or the date
  /// change; while it refreshes, the previous value stays available.
  HabitDetailProvider._({
    required HabitDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'habitDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitDetailHash();

  @override
  String toString() {
    return r'habitDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<HabitDetail?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HabitDetail?> create(Ref ref) {
    final argument = this.argument as String;
    return habitDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitDetailHash() => r'c22bcfd616889ff181dca2356575c3484c8bb44d';

/// The Habit detail of [id] for today, or `null` once the habit is deleted
/// or if it never existed. Re-evaluated when the habit, check-ins or the date
/// change; while it refreshes, the previous value stays available.

final class HabitDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<HabitDetail?>, String> {
  HabitDetailFamily._()
    : super(
        retry: null,
        name: r'habitDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The Habit detail of [id] for today, or `null` once the habit is deleted
  /// or if it never existed. Re-evaluated when the habit, check-ins or the date
  /// change; while it refreshes, the previous value stays available.

  HabitDetailProvider call(String id) =>
      HabitDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'habitDetailProvider';
}
