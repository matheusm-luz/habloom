import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';
import 'package:habloom/features/checkins/domain/completed_dates.dart';

void main() {
  final instant = DateTime.utc(2026, 10, 15, 12);

  CheckIn checkIn(String id, String habitId, LocalDate date) => CheckIn(
    id: id,
    habitId: habitId,
    date: date,
    completedAt: instant,
    createdAt: instant,
    updatedAt: instant,
  );

  test('empty input gives an empty map', () {
    expect(completedDatesByHabit(const <CheckIn>[]), isEmpty);
  });

  test('check-ins are grouped by habit id', () {
    final result = completedDatesByHabit([
      checkIn('1', 'a', LocalDate(2026, 10, 14)),
      checkIn('2', 'b', LocalDate(2026, 10, 14)),
      checkIn('3', 'a', LocalDate(2026, 10, 15)),
    ]);
    expect(result, {
      'a': {LocalDate(2026, 10, 14), LocalDate(2026, 10, 15)},
      'b': {LocalDate(2026, 10, 14)},
    });
  });

  test('duplicate dates collapse into one entry', () {
    final result = completedDatesByHabit([
      checkIn('1', 'a', LocalDate(2026, 10, 14)),
      checkIn('2', 'a', LocalDate(2026, 10, 14)),
    ]);
    expect(result['a'], hasLength(1));
  });
}
