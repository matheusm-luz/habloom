import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/features/settings/presentation/settings_screen.dart';
import 'package:habloom/features/settings/presentation/widgets/settings_row.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../helpers/settings_router.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('pt'),
  }) => pumpSettingsRoute(
    tester,
    initialLocation: AppRoutes.settings,
    screen: const SettingsScreen(),
    locale: locale,
  );

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(SettingsRow));

  testWidgets('app bar reads "Configurações"', (tester) async {
    await pumpScreen(tester);
    expect(find.widgetWithText(AppBar, 'Configurações'), findsOneWidget);
  });

  testWidgets('shows Backup e dados then Sobre o Habloom', (tester) async {
    await pumpScreen(tester);

    final rows = tester
        .widgetList<SettingsRow>(find.byType(SettingsRow))
        .toList();
    expect(rows.map((r) => r.title), ['Backup e dados', 'Sobre o Habloom']);

    final backup = rows.first;
    expect(backup.icon, LucideIcons.archive);
    expect(backup.subtitle, 'Exportar e importar seus hábitos');
    expect(find.text('Exportar e importar seus hábitos'), findsOneWidget);
    expect(
      find.descendant(
        of: row('Backup e dados'),
        matching: find.byIcon(LucideIcons.chevronRight),
      ),
      findsOneWidget,
    );

    final about = rows.last;
    expect(about.icon, LucideIcons.info);
    expect(about.subtitle, isNull);
    expect(
      find.descendant(
        of: row('Sobre o Habloom'),
        matching: find.byIcon(LucideIcons.chevronRight),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping Backup e dados opens Backup', (tester) async {
    await pumpScreen(tester);
    await tester.tap(row('Backup e dados'));
    await tester.pumpAndSettle();
    expect(find.text('stub:backup'), findsOneWidget);
  });

  testWidgets('tapping Sobre o Habloom opens About', (tester) async {
    await pumpScreen(tester);
    await tester.tap(row('Sobre o Habloom'));
    await tester.pumpAndSettle();
    expect(find.text('stub:about'), findsOneWidget);
  });

  testWidgets('en-US copy', (tester) async {
    await pumpScreen(tester, locale: const Locale('en'));
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
    expect(find.text('Backup and data'), findsOneWidget);
    expect(find.text('Export and import your habits'), findsOneWidget);
    expect(find.text('About Habloom'), findsOneWidget);
  });
}
