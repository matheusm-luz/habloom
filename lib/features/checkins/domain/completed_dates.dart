import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';

/// The dates of [checkIns], grouped by habit id. Habits without a check-in
/// are absent from the map.
Map<String, Set<LocalDate>> completedDatesByHabit(Iterable<CheckIn> checkIns) {
  final result = <String, Set<LocalDate>>{};
  for (final checkIn in checkIns) {
    (result[checkIn.habitId] ??= <LocalDate>{}).add(checkIn.date);
  }
  return result;
}
