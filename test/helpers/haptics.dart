import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the `HapticFeedback.vibrate` calls made on the platform channel
/// (for example `'HapticFeedbackType.lightImpact'`) until the test ends.
/// Other platform calls are answered with `null`.
List<String> recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}
