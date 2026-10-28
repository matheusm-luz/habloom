import 'package:meta/meta.dart';

/// A calendar date without time of day or time zone.
///
/// Check-ins and every other "which day" concept use [LocalDate], never a
/// `DateTime` timestamp. Arithmetic goes through `DateTime.utc` so daylight
/// saving transitions never shift a date.
@immutable
final class LocalDate implements Comparable<LocalDate> {
  /// Creates a date, throwing an [ArgumentError] if it does not exist.
  new(this.year, this.month, this.day) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
    final maxDay = daysInMonth(year, month);
    if (day < 1 || day > maxDay) {
      throw ArgumentError.value(day, 'day', 'Must be between 1 and $maxDay');
    }
  }

  /// The calendar date of [dateTime], ignoring its time of day.
  new fromDateTime(DateTime dateTime)
    : this(dateTime.year, dateTime.month, dateTime.day);

  new _fromUtc(DateTime utc) : this(utc.year, utc.month, utc.day);

  /// Parses an ISO `yyyy-MM-dd` string, throwing a [FormatException] if it is
  /// malformed or names a date that does not exist.
  factory parse(String input) {
    final date = tryParse(input);
    if (date == null) {
      throw FormatException('Expected a valid yyyy-MM-dd date', input);
    }
    return date;
  }

  final int year;
  final int month;
  final int day;

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses an ISO `yyyy-MM-dd` string, or returns `null` if it is invalid.
  static LocalDate? tryParse(String input) {
    final match = _isoPattern.firstMatch(input);
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > daysInMonth(year, month)) return null;
    return LocalDate(year, month, day);
  }

  /// Whether [year] is a leap year in the proleptic Gregorian calendar.
  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

  /// The number of days in [month] of [year].
  static int daysInMonth(int year, int month) => switch (month) {
    2 => isLeapYear(year) ? 29 : 28,
    4 || 6 || 9 || 11 => 30,
    _ => 31,
  };

  DateTime get _utc => DateTime.utc(year, month, day);

  /// ISO weekday: Monday is 1 and Sunday is 7, matching `DateTime.monday`.
  int get weekday => _utc.weekday;

  /// The Monday of this date's week (weeks run Monday to Sunday).
  LocalDate get mondayOfWeek => minusDays(weekday - DateTime.monday);

  LocalDate plusDays(int days) =>
      LocalDate._fromUtc(DateTime.utc(year, month, day + days));

  LocalDate minusDays(int days) => plusDays(-days);

  /// The number of days from this date to [other]; negative if [other] is
  /// earlier.
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  bool isBefore(LocalDate other) => compareTo(other) < 0;

  bool isAfter(LocalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  /// The ISO `yyyy-MM-dd` representation.
  String toIsoString() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}
