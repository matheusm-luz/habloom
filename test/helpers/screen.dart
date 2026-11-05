import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The smallest screen the specs support, in dp.
const smallScreen = Size(360, 640);

/// Sets the test view to [size] dp (1 px per dp) and the system text scale
/// to [textScale], both reset when the test ends.
void setScreen(
  WidgetTester tester, {
  Size size = smallScreen,
  double textScale = 1,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Whether [finder]'s widget lies entirely inside the test view.
bool isOnScreen(WidgetTester tester, Finder finder) {
  final view = Offset.zero & tester.view.physicalSize;
  final rect = tester.getRect(finder);
  return view.contains(rect.topLeft) &&
      view.contains(rect.bottomRight - const Offset(0.01, 0.01));
}
