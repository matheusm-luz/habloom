import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/clock_ticker.dart';

import '../../helpers/fake_clock.dart';

void main() {
  group('clockTicks', () {
    test('emits now at once', () {
      fakeAsync((async) {
        final clock = FakeClock(DateTime(2026, 10, 15, 9));
        final ticks = <DateTime>[];
        final sub = clockTicks(clock, nextLocalMidnight).listen(ticks.add);

        async.flushMicrotasks();
        expect(ticks, [DateTime(2026, 10, 15, 9)]);
        unawaited(sub.cancel());
      });
    });

    test('emits again at the next boundary, and not before', () {
      fakeAsync((async) {
        final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
        final ticks = <DateTime>[];
        final sub = clockTicks(clock, nextLocalMidnight).listen(ticks.add);
        async.flushMicrotasks();

        clock.advance(const Duration(seconds: 59));
        async.elapse(const Duration(seconds: 59));
        expect(ticks, hasLength(1));

        clock.advance(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));
        expect(ticks, [DateTime(2026, 10, 15, 23, 59), DateTime(2026, 10, 16)]);

        clock.advance(const Duration(days: 1));
        async.elapse(const Duration(days: 1));
        expect(ticks.last, DateTime(2026, 10, 17));
        unawaited(sub.cancel());
      });
    });

    test('stops its timer when the subscription is cancelled', () {
      fakeAsync((async) {
        final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
        final sub = clockTicks(clock, nextLocalMidnight).listen((_) {});
        async.flushMicrotasks();
        expect(async.pendingTimers, hasLength(1));

        unawaited(sub.cancel());
        expect(async.pendingTimers, isEmpty);
      });
    });
  });

  group('nextLocalMidnight', () {
    test('from 23:59 is the next day at 00:00', () {
      expect(
        nextLocalMidnight(DateTime(2026, 10, 15, 23, 59)),
        DateTime(2026, 10, 16),
      );
    });

    test('from 00:00 exactly is the following midnight', () {
      expect(nextLocalMidnight(DateTime(2026, 10, 16)), DateTime(2026, 10, 17));
    });

    test('crosses the month end', () {
      expect(nextLocalMidnight(DateTime(2026, 10, 31, 12)), DateTime(2026, 11));
    });

    test('crosses the year end', () {
      expect(nextLocalMidnight(DateTime(2026, 12, 31, 18)), DateTime(2027));
    });

    test('on a DST change day is the start of the next calendar day', () {
      // DST changes in the US, Europe and (historically, at midnight) Brazil.
      // Whatever the test machine's zone, the result must be the next date,
      // in the future, at the first valid local time of that day.
      final days = [
        DateTime(2026, 3, 8, 12),
        DateTime(2026, 3, 29, 12),
        DateTime(2026, 10, 25, 12),
        DateTime(2026, 11, 1, 12),
        DateTime(2018, 11, 3, 12),
      ];
      for (final now in days) {
        final next = nextLocalMidnight(now);
        final expectedDay = DateTime.utc(now.year, now.month, now.day + 1);
        expect(next.isAfter(now), isTrue, reason: '$now');
        expect(
          (next.year, next.month, next.day),
          (expectedDay.year, expectedDay.month, expectedDay.day),
          reason: '$now',
        );
        expect(next.hour, lessThanOrEqualTo(1), reason: '$now');
      }
    });
  });
}
