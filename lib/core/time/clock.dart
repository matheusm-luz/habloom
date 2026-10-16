import 'package:habloom/core/time/local_date.dart';

/// Source of the current time.
///
/// This file is the only place in `lib/` allowed to call `DateTime.now()`.
/// Everything else reads the time from an injected [Clock].
abstract interface class Clock {
  /// The current local date and time.
  DateTime now();
}

/// The real system clock.
final class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that always returns the same instant, for tests.
final class FixedClock implements Clock {
  const new(this.instant);

  final DateTime instant;

  @override
  DateTime now() => instant;
}

extension ClockToday on Clock {
  /// The current local calendar date.
  LocalDate today() => LocalDate.fromDateTime(now().toLocal());
}
