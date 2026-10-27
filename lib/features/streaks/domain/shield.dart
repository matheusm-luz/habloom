/// How strong a streak's shield is: the tolerance for consecutive misses
/// grows as the habit becomes stronger.
///
/// A streak of 1–20 is [sprouting], 21–65 [growing] and 66 or more [formed]
/// ("Hábito formado"). A streak of 0 has no shield (nothing to protect).
enum ShieldLevel {
  sprouting(2),
  growing(3),
  formed(4);

  new(this.size);

  /// The number of consecutive missed scheduled days that resets the streak.
  final int size;

  /// The shield of a streak of [streak] days, or `null` when it is 0.
  /// Throws an [ArgumentError] if [streak] is negative.
  static ShieldLevel? forStreak(int streak) => switch (streak) {
    < 0 => throw ArgumentError.value(streak, 'streak', 'Must not be negative'),
    0 => null,
    < _growingFrom => sprouting,
    < _formedFrom => growing,
    _ => formed,
  };
}

const _growingFrom = 21;
const _formedFrom = 66;
