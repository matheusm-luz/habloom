import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scrolls the screen's [Scrollable] until [finder] is built, then brings it
/// fully into view, so a tap on its center lands on it.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 100);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// [reveal]s [finder], taps it and waits for the UI to settle.
Future<void> revealAndTap(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
