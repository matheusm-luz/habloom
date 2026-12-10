import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/features/settings/presentation/about_screen.dart';
import 'package:habloom/features/settings/presentation/settings_screen.dart';

import '../../../helpers/settings_router.dart';

/// Spec 009, AC9: Configurações and About at 360 × 640 dp, with the default
/// and the largest text scale.
void main() {
  Future<void> open(
    WidgetTester tester, {
    required String location,
    required Widget screen,
    required double textScale,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpSettingsRoute(tester, initialLocation: location, screen: screen);
  }

  final screens = [
    (
      AppRoutes.settings,
      const SettingsScreen(),
      'Configurações',
      ['Backup e dados', 'Sobre o Habloom'],
    ),
    (
      AppRoutes.about,
      const AboutScreen(),
      'Sobre o Habloom',
      ['Política de privacidade', 'Licenças de código aberto'],
    ),
  ];

  for (final (location, screen, title, rows) in screens) {
    for (final textScale in [1.0, 2.0]) {
      group('$title at 360 × 640, text scale $textScale', () {
        testWidgets('no overflow; every row reachable by scrolling', (
          tester,
        ) async {
          await open(
            tester,
            location: location,
            screen: screen,
            textScale: textScale,
          );
          expect(tester.takeException(), isNull);
          for (final row in rows) {
            await tester.scrollUntilVisible(find.text(row), 100);
            expect(find.text(row), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        });

        testWidgets('tap targets, labels and contrast', (tester) async {
          final handle = tester.ensureSemantics();
          await open(
            tester,
            location: location,
            screen: screen,
            textScale: textScale,
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });

        testWidgets('the app bar title is a header', (tester) async {
          final handle = tester.ensureSemantics();
          await open(
            tester,
            location: location,
            screen: screen,
            textScale: textScale,
          );
          final node = tester.getSemantics(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text(title),
            ),
          );
          expect(node, isSemantics(label: title, isHeader: true));
          handle.dispose();
        });
      });
    }
  }

  testWidgets('the About logo is one "Habloom" node', (tester) async {
    final handle = tester.ensureSemantics();
    await open(
      tester,
      location: AppRoutes.about,
      screen: const AboutScreen(),
      textScale: 1,
    );
    final node = tester.getSemantics(find.byType(HabloomLogo));
    expect(node.label, 'Habloom');
    expect(node.childrenCount, 0);
    expect(find.bySemanticsLabel('Habloom'), findsOneWidget);
    handle.dispose();
  });
}
