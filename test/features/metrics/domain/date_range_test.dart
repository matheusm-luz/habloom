import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/metrics/domain/date_range.dart';

void main() {
  final sep29 = LocalDate(2026, 9, 29);
  final oct2 = LocalDate(2026, 10, 2);

  test('asserts first is not after last', () {
    expect(() => DateRange(oct2, sep29), throwsA(isA<AssertionError>()));
  });

  test('dates cross the month end in order', () {
    expect(DateRange(sep29, oct2).dates.toList(), [
      sep29,
      LocalDate(2026, 9, 30),
      LocalDate(2026, 10, 1),
      oct2,
    ]);
  });

  test('a one-day range has one date', () {
    expect(DateRange(oct2, oct2).dates.toList(), [oct2]);
  });

  test('contains its ends and nothing outside them', () {
    final range = DateRange(sep29, oct2);
    expect(range.contains(sep29), isTrue);
    expect(range.contains(oct2), isTrue);
    expect(range.contains(sep29.minusDays(1)), isFalse);
    expect(range.contains(oct2.plusDays(1)), isFalse);
  });

  test('has value equality', () {
    expect(DateRange(sep29, oct2), DateRange(sep29, oct2));
    expect(DateRange(sep29, oct2).hashCode, DateRange(sep29, oct2).hashCode);
    expect(DateRange(sep29, oct2), isNot(DateRange(sep29, sep29)));
  });
}
