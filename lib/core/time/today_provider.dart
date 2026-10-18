import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/clock_ticker.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'today_provider.g.dart';

/// Today's local date, re-emitted at each local midnight and when the app
/// returns to the foreground. Equal dates are not emitted twice.
///
/// Android may freeze the process in the background, so the midnight timer
/// can fire late or not at all; on resume the clock is read again and the
/// timer rescheduled.
@Riverpod(keepAlive: true)
Stream<LocalDate> today(Ref ref) {
  final clock = ref.watch(clockProvider);
  final controller = StreamController<LocalDate>();
  LocalDate? last;

  void emit(DateTime now) {
    final date = LocalDate.fromDateTime(now.toLocal());
    if (date == last) return;
    last = date;
    controller.add(date);
  }

  StreamSubscription<DateTime> listenTicks() =>
      clockTicks(clock, nextLocalMidnight).listen(emit);

  var ticks = listenTicks();
  final lifecycle = AppLifecycleListener(
    onResume: () {
      unawaited(ticks.cancel());
      ticks = listenTicks();
    },
  );

  ref.onDispose(() {
    unawaited(ticks.cancel());
    lifecycle.dispose();
    unawaited(controller.close());
  });
  return controller.stream;
}
