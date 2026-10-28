import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_typography.dart';
import 'package:habloom/core/widgets/placeholder_view.dart';
import 'package:habloom/features/habits/presentation/agenda_screen.dart';
import 'package:habloom/features/habits/presentation/today_screen.dart';
import 'package:habloom/features/metrics/presentation/metrics_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/pump_app.dart';

Finder _navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(_navLabel(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bottom bar has three destinations with stroke icons', (
    tester,
  ) async {
    await pumpHabloomApp(tester);

    expect(find.byType(NavigationDestination), findsNWidgets(3));
    for (final (label, icon) in [
      ('Hoje', LucideIcons.sun),
      ('Agenda', LucideIcons.calendarDays),
      ('Métricas', LucideIcons.chartColumn),
    ]) {
      expect(_navLabel(label), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(icon),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('tapping each tab shows its screen', (tester) async {
    await pumpHabloomApp(tester);
    expect(find.byType(TodayScreen), findsOneWidget);

    await _tapTab(tester, 'Agenda');
    expect(find.byType(AgendaScreen), findsOneWidget);
    expect(find.byType(TodayScreen), findsNothing);

    await _tapTab(tester, 'Métricas');
    expect(find.byType(MetricsScreen), findsOneWidget);
    expect(find.byType(AgendaScreen), findsNothing);

    await _tapTab(tester, 'Hoje');
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(MetricsScreen), findsNothing);
  });

  testWidgets('switching tabs keeps the previous tab alive', (tester) async {
    final container = await pumpHabloomApp(tester);

    final todayAnywhere = find.byType(TodayScreen, skipOffstage: false);
    final todayElement = tester.element(todayAnywhere);
    final todayNavigator = tester.state<NavigatorState>(
      find
          .ancestor(
            of: todayAnywhere,
            matching: find.byType(Navigator, skipOffstage: false),
          )
          .first,
    );

    await _tapTab(tester, 'Agenda');
    expect(find.byType(TodayScreen), findsNothing);
    expect(todayAnywhere, findsOneWidget);
    expect(identical(tester.element(todayAnywhere), todayElement), isTrue);
    expect(todayNavigator.mounted, isTrue);

    await _tapTab(tester, 'Hoje');
    expect(identical(tester.element(todayAnywhere), todayElement), isTrue);
    final router = container.read(routerProvider);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.today,
    );
  });

  testWidgets('screen title uses Bricolage Grotesque', (tester) async {
    await pumpHabloomApp(tester);
    // Today and Agenda are real screens (specs 001, 004); Metrics is still
    // a placeholder.
    await _tapTab(tester, 'Métricas');

    final title = find.descendant(
      of: find.byType(PlaceholderView),
      matching: find.text('Métricas'),
    );
    final rendered = tester.widget<RichText>(
      find.descendant(of: title, matching: find.byType(RichText)),
    );
    expect(rendered.text.style?.fontFamily, AppTypography.displayFamily);
  });

  testWidgets('screen background is the background token', (tester) async {
    await pumpHabloomApp(tester);

    final scaffold = find.descendant(
      of: find.byType(TodayScreen),
      matching: find.byType(Scaffold),
    );
    final material = tester.widget<Material>(
      find.descendant(of: scaffold, matching: find.byType(Material)).first,
    );
    expect(material.color, AppColors.background);
  });

  testWidgets('uses go_router shell navigation', (tester) async {
    await pumpHabloomApp(tester);
    expect(find.byType(StatefulNavigationShell), findsOneWidget);
  });
}
