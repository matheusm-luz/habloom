import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/year_month.dart';

/// The cells of [month]'s calendar, weeks starting on Monday: `null` for the
/// leading and trailing slots outside the month, then every date in order.
/// The length is a multiple of 7.
List<LocalDate?> monthGridCells(YearMonth month) {
  final leading = month.firstDay.weekday - DateTime.monday;
  final cells = <LocalDate?>[
    for (var i = 0; i < leading; i++) null,
    for (var day = 1; day <= month.daysInMonth; day++)
      LocalDate(month.year, month.month, day),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return List.unmodifiable(cells);
}
