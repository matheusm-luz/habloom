import 'package:habloom/core/time/local_date.dart';

/// The default "today" of [streakCase]: Thursday 2026-10-15.
final LocalDate streakCaseToday = LocalDate(2026, 10, 15);

/// The inputs of `StreakCalculator.compute` for a daily habit, built from a
/// token string.
typedef StreakCase = ({
  LocalDate startDate,
  bool Function(LocalDate) isScheduled,
  Set<LocalDate> completedDates,
  LocalDate today,
});

/// Turns [tokens] into a daily habit history that ends the day before
/// [today]: `d` is a done day, `m` a missed day, and `d×21` (or `dx21`)
/// repeats a token. The first token is the start date. [todayChecked] adds a
/// check-in on [today].
///
/// `streakCase('d d m')` is a habit started 3 days ago, done on the first two
/// days and missed yesterday, with today still open.
StreakCase streakCase(
  String tokens, {
  LocalDate? today,
  bool todayChecked = false,
}) {
  final days = parseStreakTokens(tokens);
  final end = today ?? streakCaseToday;
  final startDate = end.minusDays(days.length);
  final completed = <LocalDate>{
    for (var i = 0; i < days.length; i++)
      if (days[i]) startDate.plusDays(i),
    if (todayChecked) end,
  };
  return (
    startDate: startDate,
    isScheduled: (_) => true,
    completedDates: completed,
    today: end,
  );
}

/// Parses `d`, `m` and `d×N` / `m×N` tokens into a list where `true` is done.
List<bool> parseStreakTokens(String tokens) {
  final pattern = RegExp(r'^([dm])(?:[×x](\d+))?$');
  final result = <bool>[];
  for (final token in tokens.split(RegExp(r'\s+'))) {
    if (token.isEmpty) continue;
    final match = pattern.firstMatch(token);
    if (match == null) {
      throw ArgumentError.value(token, 'tokens', 'Unknown streak token');
    }
    final count = int.parse(match.group(2) ?? '1');
    result.addAll(List.filled(count, match.group(1) == 'd'));
  }
  return result;
}
