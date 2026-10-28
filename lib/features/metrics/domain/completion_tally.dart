import 'package:meta/meta.dart';

/// [done] / [counted] as a whole percent rounded half up, or `null` when
/// [counted] is 0. Integer arithmetic only, so 12.5% is always 13%.
int? completionPercent(int done, int counted) =>
    counted == 0 ? null : (200 * done + counted) ~/ (2 * counted);

/// Done and counted habit-days of a set of habit-days.
@immutable
final class CompletionTally {
  const new({required this.done, required this.counted});

  /// No habit-day.
  static const CompletionTally zero = CompletionTally(done: 0, counted: 0);

  /// Counted habit-days with a live check-in.
  final int done;

  /// Habit-days that count toward the rate.
  final int counted;

  /// [completionPercent] of this tally.
  int? get percent => completionPercent(done, counted);

  CompletionTally operator +(CompletionTally other) => CompletionTally(
    done: done + other.done,
    counted: counted + other.counted,
  );

  @override
  bool operator ==(Object other) =>
      other is CompletionTally &&
      other.done == done &&
      other.counted == counted;

  @override
  int get hashCode => Object.hash(done, counted);

  @override
  String toString() => 'CompletionTally($done/$counted)';
}
