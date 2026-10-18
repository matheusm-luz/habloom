import 'package:habloom/core/time/clock.dart';

/// A clock that tests move by hand.
///
/// Timers in `fakeAsync` or `tester.pump(duration)` do not move this clock:
/// advance both together (`clock.advance(d)` then `elapse(d)` / `pump(d)`).
final class FakeClock implements Clock {
  new(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Moves the clock forward by [duration].
  void advance(Duration duration) => _now = _now.add(duration);

  /// Jumps the clock to [instant].
  // A setter named `now` would clash with `now()` from [Clock].
  // ignore: use_setters_to_change_properties
  void set(DateTime instant) => _now = instant;
}
