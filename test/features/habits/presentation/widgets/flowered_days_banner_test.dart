import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/features/habits/presentation/widgets/flowered_days_banner.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  final october = YearMonth(2026, 10);

  Future<void> pump(WidgetTester tester, int count) =>
      pumpLocalized(tester, FloweredDaysBanner(count: count, month: october));

  for (final (count, text) in [
    (7, '7 dias floridos em outubro'),
    (1, '1 dia florido em outubro'),
    (0, 'Nenhum dia florido em outubro ainda'),
  ]) {
    testWidgets('$count: "$text"', (tester) async {
      await pump(tester, count);
      expect(find.text(text), findsOneWidget);
      expect(
        find.text('Cada dia completo faz seu jardim crescer.'),
        findsOneWidget,
      );
    });
  }

  testWidgets('soft green, primaryText, 40 dp flower', (tester) async {
    await pump(tester, 7);
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(FloweredDaysBanner),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).color, AppColors.primarySoft);
    expect(
      tester.widget<Text>(find.text('7 dias floridos em outubro')).style?.color,
      AppColors.primaryText,
    );
    expect(tester.getSize(find.byType(FlowerIcon)), const Size.square(40));
  });

  testWidgets('one merged semantics node', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, 7);
    expect(
      tester.getSemantics(find.text('7 dias floridos em outubro')).label,
      '7 dias floridos em outubro\n'
      'Cada dia completo faz seu jardim crescer.',
    );
    handle.dispose();
  });
}
