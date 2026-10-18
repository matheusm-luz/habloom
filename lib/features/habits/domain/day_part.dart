/// The part of the day that picks the Today greeting.
///
/// Morning is 05:00–11:59, afternoon 12:00–17:59, evening 18:00–04:59.
enum DayPart {
  morning,
  afternoon,
  evening;

  /// The part of the day of the local time [local].
  static DayPart at(DateTime local) => switch (local.hour) {
    >= _morningStart && < _afternoonStart => morning,
    >= _afternoonStart && < _eveningStart => afternoon,
    _ => evening,
  };
}

const _morningStart = 5;
const _afternoonStart = 12;
const _eveningStart = 18;

/// The next local instant strictly after [now] at which the greeting may
/// change: 05:00, 12:00, 18:00 or the next 00:00.
DateTime nextDayPartBoundary(DateTime now) {
  final local = now.toLocal();
  for (final hour in const [_morningStart, _afternoonStart, _eveningStart]) {
    final boundary = DateTime(local.year, local.month, local.day, hour);
    if (boundary.isAfter(local)) return boundary;
  }
  return DateTime(local.year, local.month, local.day + 1);
}
