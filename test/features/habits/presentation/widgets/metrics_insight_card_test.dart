import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/features/habits/presentation/widgets/metrics_insight_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  const body = '“Treinar 30 minutos” é o hábito que mais escapa às sextas.';
  const suggestion = 'Que tal planejar esse dia com mais carinho?';

  Future<void> pump(
    WidgetTester tester, {
    int weekday = 5,
    bool hasReminder = true,
  }) => pumpLocalized(
    tester,
    MetricsInsightCard(
      habitName: 'Treinar 30 minutos',
      weekday: weekday,
      hasReminder: hasReminder,
    ),
  );

  group('closing line (AC17)', () {
    testWidgets('without a reminder, it suggests one', (tester) async {
      await pump(tester, hasReminder: false);
      expect(find.text('Que tal um lembrete nesse dia?'), findsOneWidget);
      expect(find.text(suggestion), findsNothing);
    });

    testWidgets('with a reminder, the original line', (tester) async {
      await pump(tester);
      expect(find.text(suggestion), findsOneWidget);
      expect(find.text('Que tal um lembrete nesse dia?'), findsNothing);
    });
  });

  testWidgets('names the habit and the weekday', (tester) async {
    await pump(tester);
    expect(find.text('Ponto de atenção'), findsOneWidget);
    expect(find.text(body), findsOneWidget);
    expect(find.text(suggestion), findsOneWidget);
  });

  testWidgets('Saturday and Sunday use "aos"', (tester) async {
    await pump(tester, weekday: 6);
    expect(find.textContaining('escapa aos sábados.'), findsOneWidget);
    await pump(tester, weekday: 7);
    expect(find.textContaining('escapa aos domingos.'), findsOneWidget);
  });

  testWidgets('uses the alert tokens', (tester) async {
    await pump(tester);
    final decoration =
        tester
                .widget<Container>(
                  find.descendant(
                    of: find.byType(MetricsInsightCard),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration;
    expect(decoration.color, AppColors.alertBackground);
    expect(decoration.borderRadius, BorderRadius.circular(AppRadius.lg));
    final icon = tester.widget<Icon>(find.byIcon(LucideIcons.circleAlert));
    expect(icon.color, AppColors.alertText);
    for (final text in ['Ponto de atenção', body, suggestion]) {
      expect(
        tester.widget<Text>(find.text(text)).style?.color,
        AppColors.alertText,
        reason: text,
      );
    }
  });

  testWidgets('reads as one node without the icon', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(
      find.bySemanticsLabel('Ponto de atenção\n$body\n$suggestion'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
