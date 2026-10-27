import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/streaks/domain/shield.dart';
import 'package:meta/meta.dart';

/// A habit's streak state, derived from its check-ins.
@immutable
final class StreakStatus {
  const new({required this.streak, required this.best, this.missesInRow = 0});

  /// No streak, no history.
  static const StreakStatus none = StreakStatus(streak: 0, best: 0);

  /// Consecutive completed scheduled days, with tolerated misses not
  /// breaking (and not counting toward) the run.
  final int streak;

  /// The highest [streak] reached in the history; never below [streak].
  final int best;

  /// Consecutive missed scheduled days since the last completed day, while
  /// the shield holds. 0 when [streak] is 0.
  final int missesInRow;

  /// The shield protecting [streak], or `null` when [streak] is 0.
  ShieldLevel? get shieldLevel => ShieldLevel.forStreak(streak);

  /// The shield size, or 0 when there is no shield.
  int get shieldSize => shieldLevel?.size ?? 0;

  /// Whether the shield is in use: a streak with at least one miss since the
  /// last completed day. Checking in today clears it.
  bool get atRisk => streak > 0 && missesInRow > 0;

  /// The number of further consecutive misses that resets the streak (at
  /// least 1), or `null` when not [atRisk].
  int? get missesLeft => atRisk ? shieldSize - missesInRow : null;

  @override
  bool operator ==(Object other) =>
      other is StreakStatus &&
      other.streak == streak &&
      other.best == best &&
      other.missesInRow == missesInRow;

  @override
  int get hashCode => Object.hash(streak, best, missesInRow);

  @override
  String toString() =>
      'StreakStatus(streak: $streak, best: $best, missesInRow: $missesInRow)';
}

/// Computes a habit's [StreakStatus] from its completed dates.
abstract final class StreakCalculator {
  /// Walks the scheduled days from [startDate] to the day before [today],
  /// then [today] if it is completed.
  ///
  /// A completed day adds 1 to the streak and clears the misses. A missed day
  /// (scheduled, in the past, without a check-in) changes nothing while the
  /// streak is 0; otherwise it adds a miss, and the streak resets once the
  /// misses reach the shield size of the streak. Days for which [isScheduled]
  /// is false, days before [startDate] and dates after [today] in
  /// [completedDates] are ignored.
  static StreakStatus compute({
    required LocalDate startDate,
    required bool Function(LocalDate date) isScheduled,
    required Set<LocalDate> completedDates,
    required LocalDate today,
  }) {
    var streak = 0;
    var best = 0;
    var misses = 0;

    for (var date = startDate; !date.isAfter(today); date = date.plusDays(1)) {
      if (!isScheduled(date)) continue;
      if (completedDates.contains(date)) {
        streak += 1;
        misses = 0;
        if (streak > best) best = streak;
      } else if (date != today && streak > 0) {
        misses += 1;
        if (misses == ShieldLevel.forStreak(streak)!.size) {
          streak = 0;
          misses = 0;
        }
      }
    }

    return StreakStatus(streak: streak, best: best, missesInRow: misses);
  }
}
