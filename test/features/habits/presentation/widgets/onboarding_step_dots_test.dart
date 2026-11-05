import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_step_dots.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  Color dotColor(WidgetTester tester, int i) {
    final box = tester.widget<Container>(
      find.byKey(ValueKey('onboarding-dot-$i')),
    );
    return (box.decoration! as BoxDecoration).color!;
  }

  testWidgets('4 dots, the second highlighted', (tester) async {
    await pumpLocalized(
      tester,
      const OnboardingStepDots(position: 2, total: 4),
    );
    for (var i = 1; i <= 4; i++) {
      expect(find.byKey(ValueKey('onboarding-dot-$i')), findsOneWidget);
      expect(
        dotColor(tester, i),
        i == 2 ? AppColors.primary : AppColors.outlineStrong,
      );
    }
    expect(find.byKey(const ValueKey('onboarding-dot-5')), findsNothing);
  });

  testWidgets('announced as one node "Passo 2 de 4"', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(
      tester,
      const OnboardingStepDots(position: 2, total: 4),
    );
    final node = tester.getSemantics(find.byType(OnboardingStepDots));
    expect(node.label, 'Passo 2 de 4');
    expect(node.childrenCount, 0);
    semantics.dispose();
  });

  testWidgets('3 steps: "Passo 2 de 3"', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(
      tester,
      const OnboardingStepDots(position: 2, total: 3),
    );
    expect(find.bySemanticsLabel('Passo 2 de 3'), findsOneWidget);
    expect(find.byKey(const ValueKey('onboarding-dot-4')), findsNothing);
    semantics.dispose();
  });
}
