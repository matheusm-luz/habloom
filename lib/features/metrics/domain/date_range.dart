import 'package:habloom/core/time/local_date.dart';
import 'package:meta/meta.dart';

/// The dates from [first] to [last], both included.
@immutable
final class DateRange {
  new(this.first, this.last)
    : assert(!first.isAfter(last), 'first ($first) is after last ($last)');

  final LocalDate first;
  final LocalDate last;

  /// Every date of the range, oldest first.
  Iterable<LocalDate> get dates sync* {
    for (var date = first; !date.isAfter(last); date = date.plusDays(1)) {
      yield date;
    }
  }

  bool contains(LocalDate date) => !date.isBefore(first) && !date.isAfter(last);

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.first == first && other.last == last;

  @override
  int get hashCode => Object.hash(first, last);

  @override
  String toString() => 'DateRange($first..$last)';
}
