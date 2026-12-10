import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  group('at 360 dp the month title stays on one line', () {
    // The Agenda list pads the header by 16 dp on each side.
    const headerWidth = 360.0 - 2 * 16;

    Future<void> pumpMonth(
      WidgetTester tester,
      int month, {
      required Locale locale,
      required double textScale,
    }) => pumpLocalized(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: SizedBox(
            width: headerWidth,
            child: GardenHeader(
              month: YearMonth(2026, month),
              canShowPrevious: true,
              canShowNext: true,
              onPrevious: () {},
              onNext: () {},
            ),
          ),
        ),
      ),
      locale: locale,
    );

    for (final (locale, previousLabel) in [
      (const Locale('pt'), 'Mês anterior'),
      (const Locale('en'), 'Previous month'),
    ]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('${locale.languageCode}, text ×$textScale', (tester) async {
          for (var month = 1; month <= 12; month++) {
            await pumpMonth(
              tester,
              month,
              locale: locale,
              textScale: textScale,
            );
            final title = find.descendant(
              of: find.byType(GardenHeader),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Text &&
                    widget.data != null &&
                    widget.data!.contains('2026'),
              ),
            );
            final text = tester.widget<Text>(title).data!;
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(of: title, matching: find.byType(RichText)),
            );
            final lineTops = paragraph
                .getBoxesForSelection(
                  TextSelection(baseOffset: 0, extentOffset: text.length),
                )
                .map((box) => box.top)
                .toSet();
            expect(lineTops, hasLength(1), reason: '"$text" wraps');
            expect(
              tester.getRect(title).right,
              lessThanOrEqualTo(
                tester.getRect(find.byTooltip(previousLabel)).left,
              ),
              reason: '"$text" runs into the month buttons',
            );
          }
        });
      }
    }
  });

  testWidgets('taps call onPrevious / onNext once', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.tap(find.byTooltip('Próximo mês'));
    expect(previous, 1);
    expect(next, 1);
  });
}
