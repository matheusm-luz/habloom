import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_period_selector.dart';
import 'package:habloom/features/metrics/domain/metrics_period.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  Future<List<MetricsPeriod>> pump(WidgetTester tester) async {
    final selections = <MetricsPeriod>[];
    await pumpLocalized(
      tester,
      SizedBox(
        width: 360,
        child: MetricsPeriodSelector(
          selected: MetricsPeriod.week,
          onSelected: selections.add,
        ),
      ),
    );
    return selections;
  }

  Finder segment(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(MetricsPeriodSegment),
  );

  testWidgets('three equal segments at least 48 dp tall', (tester) async {
    await pump(tester);
    final sizes = [
      for (final label in ['Semana', 'Mês', 'Ano'])
        tester.getSize(segment(label)),
    ];
    for (final size in sizes) {
      expect(size.height, inInclusiveRange(48, 56));
      expect(size.width, sizes.first.width);
    }
  });

  testWidgets('the selected segment has the surface fill', (tester) async {
    await pump(tester);
    BoxDecoration decorationOf(String label) =>
        tester
                .widget<Ink>(
                  find.descendant(
                    of: segment(label),
                    matching: find.byType(Ink),
                  ),
                )
                .decoration!
            as BoxDecoration;
    Color? textColor(String label) =>
        tester.widget<Text>(find.text(label)).style?.color;

    expect(decorationOf('Semana').color, AppColors.surface);
    expect(textColor('Semana'), AppColors.textPrimary);
    expect(decorationOf('Mês').color, isNull);
    expect(textColor('Mês'), AppColors.textSecondary);
    expect(textColor('Ano'), AppColors.textSecondary);
  });

  testWidgets('tapping a segment reports its period once', (tester) async {
    final selections = await pump(tester);
    await tester.tap(find.text('Mês'));
    expect(selections, [MetricsPeriod.month]);
  });

  testWidgets('is announced as a tab bar of tabs', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    final bar = tester.getSemantics(find.byType(MetricsPeriodSelector));
    expect(bar.getSemanticsData().role, SemanticsRole.tabBar);
    expect(bar.label, 'Período');
    for (final (label, selected) in [
      ('Semana', true),
      ('Mês', false),
      ('Ano', false),
    ]) {
      final node = tester.getSemantics(segment(label));
      expect(node.getSemanticsData().role, SemanticsRole.tab, reason: label);
      expect(
        node,
        matchesSemantics(
          label: label,
          isButton: true,
          hasSelectedState: true,
          isSelected: selected,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
        reason: label,
      );
    }
    handle.dispose();
  });
}
