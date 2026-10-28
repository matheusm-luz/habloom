import 'package:meta/meta.dart';

/// How far today's progress has come.
enum DayProgressState { notStarted, inProgress, complete }

/// Today's progress: habits in "Seus hábitos" with a check-in today
/// ([done]) out of the habits in "Seus hábitos" ([total]).
///
/// Lives in `habits/domain`; the Agenda (spec 004) reuses it for the
/// progress of every date.
@immutable
final class DailyProgress {
  const new({required this.done, required this.total});

  final int done;
  final int total;

  /// Habits still to do today.
  int get remaining => total - done;

  /// [done] / [total] between 0 and 1; 0 when [total] is 0.
  double get value => total == 0 ? 0 : done / total;

  DayProgressState get state => switch (done) {
    0 => DayProgressState.notStarted,
    _ when done >= total => DayProgressState.complete,
    _ => DayProgressState.inProgress,
  };

  /// Whether going from [previous] to [next] completes the day by a check-in:
  /// [next] is complete and has more done than [previous]. Opening on a
  /// complete day (no [previous]) or removing the last unchecked habit does
  /// not count.
  static bool justCompleted(DailyProgress? previous, DailyProgress next) =>
      previous != null &&
      next.state == DayProgressState.complete &&
      next.done > previous.done;

  @override
  bool operator ==(Object other) =>
      other is DailyProgress && other.done == done && other.total == total;

  @override
  int get hashCode => Object.hash(done, total);

  @override
  String toString() => 'DailyProgress($done/$total)';
}
