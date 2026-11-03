import 'package:meta/meta.dart';

/// A wall-clock time of day with minute precision, without date or time zone.
///
/// Reminder times use [LocalTime]: 08:00 means 08:00 on the device's current
/// clock, whatever its time zone.
@immutable
final class LocalTime implements Comparable<LocalTime> {
  const new(this.hour, this.minute)
    : assert(hour >= 0 && hour <= 23, 'hour must be between 0 and 23'),
      assert(minute >= 0 && minute <= 59, 'minute must be between 0 and 59');

  /// The hour and minute of [dateTime], ignoring seconds and below.
  new fromDateTime(DateTime dateTime) : this(dateTime.hour, dateTime.minute);

  /// Parses a 24 h `HH:mm` string, throwing a [FormatException] if it is
  /// malformed or out of range.
  factory parse(String input) {
    final time = tryParse(input);
    if (time == null) {
      throw FormatException('Expected a valid HH:mm time', input);
    }
    return time;
  }

  /// The reminder time a habit gets when its reminder is turned on.
  static const LocalTime defaultReminder = LocalTime(8, 0);

  final int hour;
  final int minute;

  static final RegExp _isoPattern = RegExp(r'^(\d{2}):(\d{2})$');

  /// Parses a 24 h `HH:mm` string, or returns `null` if it is invalid.
  static LocalTime? tryParse(String input) {
    final match = _isoPattern.firstMatch(input);
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return LocalTime(hour, minute);
  }

  /// Minutes since midnight, from 0 to 1439.
  int get minuteOfDay => hour * 60 + minute;

  @override
  int compareTo(LocalTime other) => minuteOfDay.compareTo(other.minuteOfDay);

  /// The 24 h `HH:mm` representation, zero-padded.
  String toIsoString() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  bool operator ==(Object other) =>
      other is LocalTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => toIsoString();
}
