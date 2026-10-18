import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Listens to [provider] in [container] until its data matches [test], and
/// returns that data. Fails after [timeout].
Future<T> waitForData<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
  bool Function(T value) test, {
  Duration timeout = const Duration(seconds: 5),
}) {
  final completer = Completer<T>();
  final subscription = container.listen(provider, (_, next) {
    if (next case AsyncData(:final value) when !completer.isCompleted) {
      if (test(value)) completer.complete(value);
    }
  }, fireImmediately: true);
  return completer.future.timeout(timeout).whenComplete(subscription.close);
}
