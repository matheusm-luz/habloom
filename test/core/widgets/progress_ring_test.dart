import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/widgets/progress_ring.dart';

void main() {
  const color = Color(0xFF000001);
  const track = Color(0xFF000002);

  Widget ring(double value, {bool disableAnimations = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: ProgressRing(
          value: value,
          size: 84,
          strokeWidth: 9,
          color: color,
          trackColor: track,
          center: const Text('2/5'),
        ),
      ),
    ),
  );

  Finder painter() => find.descendant(
    of: find.byType(ProgressRing),
    matching: find.byType(CustomPaint),
  );

  for (final value in [0.4, 1.0]) {
    testWidgets('draws the track and a ${value * 100}% arc', (tester) async {
      await tester.pumpWidget(ring(value));
      expect(
        painter(),
        paints
          ..circle(color: track, strokeWidth: 9, style: PaintingStyle.stroke)
          ..arc(
            startAngle: -math.pi / 2,
            sweepAngle: 2 * math.pi * value,
            color: color,
            strokeWidth: 9,
            strokeCap: StrokeCap.round,
          ),
      );
    });
  }

  testWidgets('at 0 only the track is drawn', (tester) async {
    await tester.pumpWidget(ring(0));
    expect(painter(), paints..circle(color: track));
    expect(painter(), isNot(paints..arc()));
  });

  testWidgets('a change animates', (tester) async {
    await tester.pumpWidget(ring(0.2));
    await tester.pumpWidget(ring(0.6));
    await tester.pump(const Duration(milliseconds: 16));
    expect(painter(), isNot(paints..arc(sweepAngle: 2 * math.pi * 0.6)));
    await tester.pumpAndSettle();
    expect(painter(), paints..arc(sweepAngle: 2 * math.pi * 0.6));
  });

  testWidgets('with animations disabled the change is drawn at once', (
    tester,
  ) async {
    await tester.pumpWidget(ring(0.2, disableAnimations: true));
    await tester.pumpWidget(ring(0.6, disableAnimations: true));
    expect(painter(), paints..arc(sweepAngle: 2 * math.pi * 0.6));
  });

  testWidgets('shows the center child', (tester) async {
    await tester.pumpWidget(ring(0.4));
    expect(find.text('2/5'), findsOneWidget);
  });
}
