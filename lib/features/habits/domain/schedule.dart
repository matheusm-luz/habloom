import 'package:meta/meta.dart';

/// On which weekdays a habit is expected.
///
/// Weekdays are ISO numbers (Monday is 1, Sunday is 7, as in
/// `DateTime.monday`). The constructors normalize all 7 days into
/// [DailySchedule] and reject an empty set, so a [WeekdaysSchedule] always
/// has 1 to 6 days.
///
/// In the database a schedule is a bit mask: Monday is 1, Tuesday 2, ...,
/// Sunday 64, and 127 means daily.
@immutable
sealed class Schedule {
  const new();

  /// A schedule for [weekdays]. Throws an [ArgumentError] if the set is empty
  /// or has a value outside 1..7.
  factory fromWeekdays(Iterable<int> weekdays) {
    var mask = 0;
    for (final day in weekdays) {
      mask |= _bit(day);
    }
    if (mask == 0) {
      throw ArgumentError.value(weekdays, 'weekdays', 'Must not be empty');
    }
    return Schedule.fromMask(mask);
  }

  /// The schedule stored as [mask]. Throws an [ArgumentError] unless the mask
  /// is between 1 and 127.
  factory fromMask(int mask) {
    if (mask < 1 || mask > dailyMask) {
      throw ArgumentError.value(mask, 'mask', 'Must be between 1 and 127');
    }
    return mask == dailyMask ? const DailySchedule() : WeekdaysSchedule._(mask);
  }

  /// The mask of a schedule that includes every day.
  static const int dailyMask = 127;

  static int _bit(int isoWeekday) {
    RangeError.checkValueInInterval(isoWeekday, 1, 7, 'isoWeekday');
    return 1 << (isoWeekday - 1);
  }

  /// The bit mask stored in `weekdays_mask`.
  int toMask();

  /// Whether this schedule includes [isoWeekday].
  bool includes(int isoWeekday) => toMask() & _bit(isoWeekday) != 0;

  /// The included ISO weekdays, Monday first.
  List<int> get weekdays => [
    for (var day = 1; day <= 7; day++)
      if (includes(day)) day,
  ];

  @override
  bool operator ==(Object other) =>
      other is Schedule && other.toMask() == toMask();

  @override
  int get hashCode => toMask().hashCode;
}

/// Every day of the week.
final class DailySchedule extends Schedule {
  const new();

  @override
  int toMask() => Schedule.dailyMask;

  @override
  String toString() => 'DailySchedule()';
}

/// A set of 1 to 6 weekdays. Build it with [Schedule.fromWeekdays].
final class WeekdaysSchedule extends Schedule {
  const new _(this._mask);

  final int _mask;

  @override
  int toMask() => _mask;

  @override
  String toString() => 'WeekdaysSchedule($weekdays)';
}
