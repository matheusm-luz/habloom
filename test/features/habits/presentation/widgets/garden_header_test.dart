import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/year_month.dart';
import 'package:habloom/features/habits/presentation/widgets/garden_header.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  var previous = 0;
  var next = 0;

  setUp(() => previous = next = 0);

  Future<void> pump(
    WidgetTester tester, {
    bool canShowPrevious = true,
    bool canShowNext = true,
    Locale locale = const Locale('pt'),
  }) => pumpLocalized(
    tester,
    GardenHeader(
      month: YearMonth(2026, 10),
      canShowPrevious: canShowPrevious,
      canShowNext: canShowNext,
      onPrevious: () => previous++,
      onNext: () => next++,
    ),
    locale: locale,
  );

  IconButton button(WidgetTester tester, String tooltip) => tester.widget(
    find.ancestor(
      of: find.byTooltip(tooltip),
      matching: find.byType(IconButton),
    ),
  );

  testWidgets('subtitle above the month title', (tester) async {
    await pump(tester);
    final subtitle = tester.getTopLeft(find.text('Seu jardim de hábitos'));
    final title = tester.getTopLeft(find.text('Outubro de 2026'));
    expect(subtitle.dy, lessThan(title.dy));
  });

  testWidgets('en-US title', (tester) async {
    await pump(tester, locale: const Locale('en'));
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.byTooltip('Previous month'), findsOneWidget);
    expect(find.byTooltip('Next month'), findsOneWidget);
  });

  testWidgets('two 48×48 labelled month buttons', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    for (final label in ['Mês anterior', 'Próximo mês']) {
      final finder = find.ancestor(
        of: find.byTooltip(label),
        matching: find.byType(IconButton),
      );
      expect(tester.getSize(finder), const Size(48, 48));
      // The tooltip is the button's accessible name.
      final data = tester.getSemantics(finder).getSemanticsData();
      expect(data.tooltip, label);
      expect(data.flagsCollection.isButton, isTrue);
    }
    handle.dispose();
  });

  testWidgets('disabled at the ends', (tester) async {
    await pump(tester, canShowPrevious: false);
    expect(button(tester, 'Mês anterior').onPressed, isNull);
    expect(button(tester, 'Próximo mês').onPressed, isNotNull);

    await pump(tester, canShowNext: false);
    expect(button(tester, 'Mês anterior').onPressed, isNotNull);
    expect(button(tester, 'Próximo mês').onPressed, isNull);
  });

  testWidgets('taps call onPrevious / onNext once', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.tap(find.byTooltip('Próximo mês'));
    expect(previous, 1);
    expect(next, 1);
  });
}
