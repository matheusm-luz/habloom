// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'metrics_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The selected Metrics period. Opens on [MetricsPeriod.week] and is kept
/// while the app runs (going to Habit detail or another tab and back), but
/// not across a restart.

@ProviderFor(MetricsPeriodController)
final metricsPeriodControllerProvider = MetricsPeriodControllerProvider._();

/// The selected Metrics period. Opens on [MetricsPeriod.week] and is kept
/// while the app runs (going to Habit detail or another tab and back), but
/// not across a restart.
final class MetricsPeriodControllerProvider
    extends $NotifierProvider<MetricsPeriodController, MetricsPeriod> {
  /// The selected Metrics period. Opens on [MetricsPeriod.week] and is kept
  /// while the app runs (going to Habit detail or another tab and back), but
  /// not across a restart.
  MetricsPeriodControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metricsPeriodControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metricsPeriodControllerHash();

  @$internal
  @override
  MetricsPeriodController create() => MetricsPeriodController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MetricsPeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MetricsPeriod>(value),
    );
  }
}

String _$metricsPeriodControllerHash() =>
    r'374aae0ce48c5495756338debcf0ce241813261a';

/// The selected Metrics period. Opens on [MetricsPeriod.week] and is kept
/// while the app runs (going to Habit detail or another tab and back), but
/// not across a restart.

abstract class _$MetricsPeriodController extends $Notifier<MetricsPeriod> {
  MetricsPeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MetricsPeriod, MetricsPeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MetricsPeriod, MetricsPeriod>,
              MetricsPeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The Metrics board for the selected period. Re-evaluated when habits,
/// check-ins, the date or the period change; while it refreshes, the
/// previous value stays available.

@ProviderFor(metricsBoard)
final metricsBoardProvider = MetricsBoardProvider._();

/// The Metrics board for the selected period. Re-evaluated when habits,
/// check-ins, the date or the period change; while it refreshes, the
/// previous value stays available.

final class MetricsBoardProvider
    extends
        $FunctionalProvider<
          AsyncValue<MetricsBoard>,
          MetricsBoard,
          FutureOr<MetricsBoard>
        >
    with $FutureModifier<MetricsBoard>, $FutureProvider<MetricsBoard> {
  /// The Metrics board for the selected period. Re-evaluated when habits,
  /// check-ins, the date or the period change; while it refreshes, the
  /// previous value stays available.
  MetricsBoardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'metricsBoardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$metricsBoardHash();

  @$internal
  @override
  $FutureProviderElement<MetricsBoard> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MetricsBoard> create(Ref ref) {
    return metricsBoard(ref);
  }
}

String _$metricsBoardHash() => r'5784b10d013c9d11fb649c83a37354e098c7c9cc';
