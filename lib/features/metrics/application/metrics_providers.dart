import 'package:habloom/core/time/today_provider.dart';
// Metrics shows habits and check-ins; reading other features'
// `application/` and `domain/` is allowed (AGENTS.md rule 4).
import 'package:habloom/features/checkins/application/check_ins_providers.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/metrics_board.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'metrics_providers.g.dart';

/// The selected Metrics period. Opens on [MetricsPeriod.week] and is kept
/// while the app runs (going to Habit detail or another tab and back), but
/// not across a restart.
@Riverpod(keepAlive: true)
class MetricsPeriodController extends _$MetricsPeriodController {
  @override
  MetricsPeriod build() => MetricsPeriod.week;

  // A method, as the other controllers' actions, so it can be passed as the
  // selector's callback.
  // ignore: use_setters_to_change_properties
  void select(MetricsPeriod period) => state = period;
}

/// The Metrics board for the selected period. Re-evaluated when habits,
/// check-ins, the date or the period change; while it refreshes, the
/// previous value stays available.
@riverpod
Future<MetricsBoard> metricsBoard(Ref ref) async {
  final period = ref.watch(metricsPeriodControllerProvider);
  final habits = await ref.watch(habitsProvider.future);
  final completed = await ref.watch(completedDatesProvider.future);
  final today = await ref.watch(todayProvider.future);
  return MetricsBoard.from(
    habits: habits,
    completedDates: completed,
    today: today,
    period: period,
  );
}
