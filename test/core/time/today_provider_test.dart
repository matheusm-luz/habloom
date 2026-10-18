import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';

import '../../helpers/fake_clock.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  void lifecycle(List<AppLifecycleState> states) =>
      states.forEach(binding.handleAppLifecycleStateChanged);

  /// Listens to [todayProvider] with [clock] and collects each date.
  ({ProviderContainer container, List<LocalDate> dates}) listen(
    FakeClock clock,
  ) {
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(clock)],
    );
    final dates = <LocalDate>[];
    container.listen(todayProvider, (_, next) {
      if (next case AsyncData(:final value)) dates.add(value);
    }, fireImmediately: true);
    return (container: container, dates: dates);
  }

  test('first value is clock.today()', () {
    fakeAsync((async) {
      final (:container, :dates) = listen(FakeClock(DateTime(2026, 10, 15, 9)));
      async.flushMicrotasks();
      expect(dates, [LocalDate(2026, 10, 15)]);
      container.dispose();
    });
  });

  test('emits the new date after midnight', () {
    fakeAsync((async) {
      final clock = FakeClock(DateTime(2026, 10, 15, 23, 59));
      final (:container, :dates) = listen(clock);
      async.flushMicrotasks();

      clock.advance(const Duration(minutes: 1));
      async.elapse(const Duration(minutes: 1));
      expect(dates, [LocalDate(2026, 10, 15), LocalDate(2026, 10, 16)]);

      clock.advance(const Duration(days: 1));
      async.elapse(const Duration(days: 1));
      expect(dates.last, LocalDate(2026, 10, 17));
      container.dispose();
    });
  });

  test('does not re-emit an equal date', () {
    fakeAsync((async) {
      final clock = FakeClock(DateTime(2026, 10, 15, 9));
      final (:container, :dates) = listen(clock);

      // The process slept: the timer fires at fake midnight, but the clock
      // still reads the same day.
      async.elapse(const Duration(hours: 15));
      lifecycle(const [AppLifecycleState.resumed]);
      async.flushMicrotasks();
      expect(dates, [LocalDate(2026, 10, 15)]);
      container.dispose();
    });
  });

  test('reads the clock again when the app resumes', () {
    fakeAsync((async) {
      final clock = FakeClock(DateTime(2026, 10, 15, 22));
      final (:container, :dates) = listen(clock);
      async.flushMicrotasks();

      lifecycle(const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      // The midnight timer never fired while the app was frozen.
      clock.set(DateTime(2026, 10, 17, 8));
      lifecycle(const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      async.flushMicrotasks();
      expect(dates, [LocalDate(2026, 10, 15), LocalDate(2026, 10, 17)]);

      // The timer was rescheduled from the new time.
      clock.advance(const Duration(hours: 16));
      async.elapse(const Duration(hours: 16));
      expect(dates.last, LocalDate(2026, 10, 18));
      container.dispose();
    });
  });

  test('cancels its timer when disposed', () {
    fakeAsync((async) {
      final (:container, dates: _) = listen(FakeClock(DateTime(2026, 10, 15)));
      async.flushMicrotasks();
      expect(async.pendingTimers, isNotEmpty);
      container.dispose();
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    });
  });
}
