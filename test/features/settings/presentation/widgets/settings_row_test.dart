import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/presentation/widgets/settings_row.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/pump_widget.dart';

void main() {
  Future<void> pumpRow(
    WidgetTester tester, {
    String? subtitle,
    SettingsRowKind kind = SettingsRowKind.screen,
    String? hint,
    VoidCallback? onTap,
  }) => pumpLocalized(
    tester,
    SettingsRow(
      icon: LucideIcons.info,
      title: 'Sobre o Habloom',
      subtitle: subtitle,
      kind: kind,
      hint: hint,
      onTap: onTap ?? () {},
    ),
  );

  testWidgets('shows the icon, title and a chevron', (tester) async {
    await pumpRow(tester);
    expect(find.byIcon(LucideIcons.info), findsOneWidget);
    expect(find.text('Sobre o Habloom'), findsOneWidget);
    expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
    expect(find.byIcon(LucideIcons.externalLink), findsNothing);
    final texts = find.descendant(
      of: find.byType(SettingsRow),
      matching: find.byType(Text),
    );
    expect(texts, findsOneWidget);
  });

  testWidgets('shows the subtitle when given', (tester) async {
    await pumpRow(tester, subtitle: 'Exportar e importar seus hábitos');
    expect(find.text('Exportar e importar seus hábitos'), findsOneWidget);
  });

  testWidgets('an external row shows the external-link icon', (tester) async {
    await pumpRow(tester, kind: SettingsRowKind.external);
    expect(find.byIcon(LucideIcons.externalLink), findsOneWidget);
    expect(find.byIcon(LucideIcons.chevronRight), findsNothing);
  });

  for (final subtitle in [null, 'Exportar e importar seus hábitos']) {
    testWidgets('is at least 48 dp tall (subtitle: $subtitle)', (tester) async {
      await pumpRow(tester, subtitle: subtitle);
      expect(
        tester.getSize(find.byType(SettingsRow)).height,
        greaterThanOrEqualTo(48),
      );
    });
  }

  testWidgets('is one button node with title, subtitle and hint', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpRow(
      tester,
      subtitle: 'Exportar e importar seus hábitos',
      hint: 'Abre no navegador',
    );
    expect(
      tester.getSemantics(find.byType(SettingsRow)),
      isSemantics(
        label: 'Sobre o Habloom\nExportar e importar seus hábitos',
        hint: 'Abre no navegador',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel('Sobre o Habloom'), findsNothing);
    handle.dispose();
  });

  testWidgets('without a subtitle the label is the title', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRow(tester);
    expect(
      tester.getSemantics(find.byType(SettingsRow)),
      isSemantics(label: 'Sobre o Habloom', isButton: true),
    );
    handle.dispose();
  });

  testWidgets('tapping calls onTap', (tester) async {
    var taps = 0;
    await pumpRow(tester, onTap: () => taps++);
    await tester.tap(find.byType(SettingsRow));
    expect(taps, 1);
  });
}
