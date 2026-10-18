import 'dart:async';

import 'package:habloom/core/time/clock.dart';

/// Emits [clock]'s `now()` at once on listen, then again each time a
/// boundary given by [nextBoundary] is reached.
///
/// [nextBoundary] must return an instant strictly after the `now` it gets.
/// The stream reads the clock again when its timer fires, so a timer that
/// fires late (a frozen app process) still emits the right time. Cancelling
/// the subscription cancels the timer.
Stream<DateTime> clockTicks(
  Clock clock,
  DateTime Function(DateTime now) nextBoundary,
) {
  Timer? timer;
  late final StreamController<DateTime> controller;

  void tick() {
    final now = clock.now();
    controller.add(now);
    final delay = nextBoundary(now).difference(now);
    // Guards against a busy loop if a boundary is not in the future.
    timer = Timer(delay > Duration.zero ? delay : _minDelay, tick);
  }

  controller = StreamController<DateTime>(
    onListen: tick,
    onCancel: () => timer?.cancel(),
  );
  return controller.stream;
}

const _minDelay = Duration(seconds: 1);

/// The next local midnight strictly after [now]: 00:00 of the following
/// calendar day (or the first valid local time of it on a DST change day).
DateTime nextLocalMidnight(DateTime now) {
  final local = now.toLocal();
  return DateTime(local.year, local.month, local.day + 1);
}
