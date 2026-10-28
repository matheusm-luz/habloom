import 'package:habloom/core/time/local_date.dart';
import 'package:meta/meta.dart';

/// A calendar month of a year, without a day.
@immutable
final class YearMonth implements Comparable<YearMonth> {
  /// Creates a month, throwing an [ArgumentError] if [month] is not 1..12.
  new(this.year, this.month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
  }

  /// The month [date] falls in.
  new of(LocalDate date) : this(date.year, date.month);

  final int year;
  final int month;

  int get daysInMonth => LocalDate.daysInMonth(year, month);

  LocalDate get firstDay => LocalDate(year, month, 1);

  LocalDate get lastDay => LocalDate(year, month, daysInMonth);

  /// The month [months] after this one (before it when negative).
  YearMonth plusMonths(int months) {
    final index = year * 12 + (month - 1) + months;
    return YearMonth(index ~/ 12, index % 12 + 1);
  }

  /// Whether [date] falls in this month.
  bool contains(LocalDate date) => date.year == year && date.month == month;

  bool isBefore(YearMonth other) => compareTo(other) < 0;

  bool isAfter(YearMonth other) => compareTo(other) > 0;

  @override
  int compareTo(YearMonth other) {
    if (year != other.year) return year.compareTo(other.year);
    return month.compareTo(other.month);
  }

  @override
  bool operator ==(Object other) =>
      other is YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  /// The ISO `yyyy-MM` representation.
  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
}
