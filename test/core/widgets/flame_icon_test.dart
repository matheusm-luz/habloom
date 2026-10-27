import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/core/widgets/flame_icon.dart';

void main() {
  Future<void> pumpFlame(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: const Center(child: FlameIcon()),
    ),
  );

  testWidgets('paints the flame fill and its outline', (tester) async {
    await pumpFlame(tester);
    expect(tester.getSize(find.byType(FlameIcon)), const Size.square(14));
    expect(
      find.descendant(
        of: find.byType(FlameIcon),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..path(color: AppColors.flame, style: PaintingStyle.fill)
        ..path(color: AppColors.flameDeep, style: PaintingStyle.stroke),
    );
  });

  testWidgets('is excluded from semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpFlame(tester);
    expect(
      find.descendant(
        of: find.byType(FlameIcon),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });
}
