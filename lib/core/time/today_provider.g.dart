// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Today's local date, re-emitted at each local midnight and when the app
/// returns to the foreground. Equal dates are not emitted twice.
///
/// Android may freeze the process in the background, so the midnight timer
/// can fire late or not at all; on resume the clock is read again and the
/// timer rescheduled.

@ProviderFor(today)
final todayProvider = TodayProvider._();

/// Today's local date, re-emitted at each local midnight and when the app
/// returns to the foreground. Equal dates are not emitted twice.
///
/// Android may freeze the process in the background, so the midnight timer
/// can fire late or not at all; on resume the clock is read again and the
/// timer rescheduled.

final class TodayProvider
    extends
        $FunctionalProvider<AsyncValue<LocalDate>, LocalDate, Stream<LocalDate>>
    with $FutureModifier<LocalDate>, $StreamProvider<LocalDate> {
  /// Today's local date, re-emitted at each local midnight and when the app
  /// returns to the foreground. Equal dates are not emitted twice.
  ///
  /// Android may freeze the process in the background, so the midnight timer
  /// can fire late or not at all; on resume the clock is read again and the
  /// timer rescheduled.
  TodayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHash();

  @$internal
  @override
  $StreamProviderElement<LocalDate> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<LocalDate> create(Ref ref) {
    return today(ref);
  }
}

String _$todayHash() => r'642c38cb14d814b4089ca2720772f6cbbb04c9ec';
