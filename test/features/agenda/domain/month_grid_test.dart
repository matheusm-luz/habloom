import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/agenda/domain/month_grid.dart';

void main() {
  group('monthGridCells', () {
    for (final (month, leading, length) in [
      (YearMonth(2026, 10), 3, 35), // starts on Thursday
      (YearMonth(2027, 2), 0, 28), // starts on Monday, no padding
      (YearMonth(2028, 2), 1, 35), // leap year, starts on Tuesday
      (YearMonth(2026, 3), 6, 42), // starts on Sunday
    ]) {
      test('$month: $leading leading, $length cells', () {
        final cells = monthGridCells(month);
        expect(cells.length, length);
        expect(cells.length % 7, 0);
        expect(cells.take(leading), everyElement(isNull));
        expect(cells[leading], month.firstDay);
        expect(cells.whereType<LocalDate>().toList(), [
          for (var day = 1; day <= month.daysInMonth; day++)
            LocalDate(month.year, month.month, day),
        ]);
        expect(cells.skip(leading + month.daysInMonth), everyElement(isNull));
      });
    }

    test('Feb 2028 has 29 dates', () {
      expect(
        monthGridCells(YearMonth(2028, 2)).whereType<LocalDate>(),
        hasLength(29),
      );
    });
  });
}
