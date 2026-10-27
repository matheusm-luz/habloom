import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/features/habits/presentation/widgets/at_risk_notice.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final cases = <(int, int, Locale, String)>[
    (
      2,
      1,
      const Locale('pt'),
      'Sequência em risco: faça hoje para não perder seus 2 dias.',
    ),
    (
      1,
      1,
      const Locale('pt'),
      'Sequência em risco: faça hoje para não perder seu 1 dia.',
    ),
    (
      21,
      2,
      const Locale('pt'),
      'Sequência em risco: você perdeu o último dia. '
          'Faça hoje para proteger seus 21 dias.',
    ),
    (
      2,
      1,
      const Locale('en'),
      'Streak at risk: do it today to keep your 2-day streak.',
    ),
    (
      21,
      2,
      const Locale('en'),
      'Streak at risk: you missed the last day. '
          'Do it today to protect your 21-day streak.',
    ),
  ];

  for (final (streak, missesLeft, locale, expected) in cases) {
    testWidgets('$locale streak $streak, $missesLeft left', (tester) async {
      await pumpLocalized(
        tester,
        AtRiskNotice(streak: streak, missesLeft: missesLeft),
        locale: locale,
      );
      expect(find.text(expected), findsOneWidget);
    });
  }

  testWidgets('uses the alert colors', (tester) async {
    await pumpLocalized(tester, const AtRiskNotice(streak: 2, missesLeft: 1));
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(AtRiskNotice),
        matching: find.byType(Container),
      ),
    );
    expect((box.decoration! as BoxDecoration).color, AppColors.alertBackground);
    final text = tester.widget<Text>(find.byType(Text));
    expect(text.style?.color, AppColors.alertText);
  });
}
