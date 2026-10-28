import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/features/habits/presentation/widgets/shield_card.dart';
import 'package:habloom/features/streaks/domain/shield.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  BoxDecoration tileDecoration(WidgetTester tester, ShieldLevel level) {
    final tile = find.byWidgetPredicate(
      (w) => w is ShieldLevelTile && w.level == level,
    );
    final box = tester.widget<Container>(
      find.descendant(of: tile, matching: find.byType(Container)).first,
    );
    return box.decoration! as BoxDecoration;
  }

  bool isCurrent(WidgetTester tester, ShieldLevel level) => tester
      .widget<ShieldLevelTile>(
        find.byWidgetPredicate((w) => w is ShieldLevelTile && w.level == level),
      )
      .current;

  group('AC4: active shield', () {
    final cases = <(int, int, String, String, ShieldLevel)>[
      (1, 1, '1 dia', '2º', ShieldLevel.sprouting),
      (20, 1, '1 dia', '2º', ShieldLevel.sprouting),
      (21, 2, '2 dias', '3º', ShieldLevel.growing),
      (65, 2, '2 dias', '3º', ShieldLevel.growing),
      (66, 3, '3 dias', '4º', ShieldLevel.formed),
    ];

    for (final (streak, level, days, ordinal, shield) in cases) {
      testWidgets('streak $streak', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpLocalized(tester, ShieldCard(streak: streak));

        expect(find.text('Escudo nível $level ativo'), findsOneWidget);
        expect(find.byIcon(LucideIcons.shieldCheck), findsOneWidget);
        expect(
          find.text(
            'Você pode ficar até $days sem cumprir. No $ordinal dia seguido '
            'sem, a chama some e a contagem volta a zero.',
            findRichText: true,
          ),
          findsOneWidget,
        );
        final rich = tester.widget<RichText>(
          find.byWidgetPredicate(
            (w) =>
                w is RichText &&
                w.text.toPlainText().startsWith('Você pode ficar'),
          ),
        );
        final bold = <String>[];
        rich.text.visitChildren((span) {
          if (span is TextSpan && span.style?.fontWeight == FontWeight.w700) {
            bold.add(span.text ?? '');
          }
          return true;
        });
        expect(bold, [days]);

        for (final other in ShieldLevel.values) {
          final decoration = tileDecoration(tester, other);
          final border = decoration.border as Border?;
          if (other == shield) {
            expect(isCurrent(tester, other), isTrue);
            expect(border?.top.color, AppColors.primary);
            expect(border?.top.width, 2);
            expect(decoration.color, AppColors.primarySoft);
          } else {
            expect(isCurrent(tester, other), isFalse);
            expect(border, isNull);
            expect(decoration.color, AppColors.surfaceMuted);
          }
        }
        expect(find.bySemanticsLabel(RegExp('nível atual')), findsOneWidget);
        handle.dispose();
      });
    }
  });

  testWidgets('AC4: streak 0 is inactive, no tile current', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpLocalized(tester, const ShieldCard(streak: 0));
    expect(find.text('Escudo inativo'), findsOneWidget);
    expect(
      find.text('Faça seu primeiro check-in para ativar o escudo.'),
      findsOneWidget,
    );
    expect(find.byIcon(LucideIcons.shield), findsOneWidget);
    expect(find.byIcon(LucideIcons.shieldCheck), findsNothing);
    for (final level in ShieldLevel.values) {
      expect(isCurrent(tester, level), isFalse);
    }
    expect(find.bySemanticsLabel(RegExp('nível atual')), findsNothing);
    handle.dispose();
  });

  testWidgets('tile texts', (tester) async {
    await pumpLocalized(tester, const ShieldCard(streak: 3));
    expect(find.text('1–20 dias'), findsOneWidget);
    expect(find.text('zera com 2 faltas'), findsOneWidget);
    expect(find.text('21–65 dias'), findsOneWidget);
    expect(find.text('zera com 3 faltas'), findsOneWidget);
    expect(find.text('66+ dias'), findsOneWidget);
    expect(find.text('Hábito formado'), findsOneWidget);
    expect(find.text('zera com 4 faltas'), findsOneWidget);
  });
}
