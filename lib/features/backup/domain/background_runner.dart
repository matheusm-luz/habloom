import 'dart:async';

/// Runs CPU-heavy backup work (encoding, parsing, merge planning) away from
/// the UI isolate. The app uses `Isolate.run`; tests use [runInline].
///
/// A task is sent to another isolate, so it must capture only plain values:
/// build it in a static or top-level function, never as a closure inside an
/// instance method.
typedef BackgroundRunner = Future<R> Function<R>(FutureOr<R> Function() task);

/// A [BackgroundRunner] that runs [task] on the current isolate.
Future<R> runInline<R>(FutureOr<R> Function() task) async => await task();
