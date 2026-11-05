import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_illustrations.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_intro_page.dart';
import 'package:habloom/features/habits/presentation/widgets/onboarding_step_dots.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

import '../../../../helpers/screen.dart';

void main() {
  var primary = 0;
  var secondary = 0;
  var skips = 0;

  setUp(() => primary = secondary = skips = 0);

  Future<void> pump(
    WidgetTester tester, {
    bool withSkip = true,
    bool withSecondary = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingIntroPage(
          position: 2,
          total: 4,
          illustration: const OnboardingStreakIllustration(),
          title: 'Sua sequência cresce com você',
          body: 'Cada dia cumprido aumenta sua sequência. ' * 6,
          primaryLabel: 'Continuar',
          onPrimary: () => primary++,
          secondaryLabel: withSecondary ? 'Agora não' : null,
          onSecondary: withSecondary ? () => secondary++ : null,
          onSkip: withSkip ? () => skips++ : null,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );

  testWidgets('top bar: dots and "Pular"', (tester) async {
    await pump(tester);
    expect(find.byType(OnboardingStepDots), findsOneWidget);
    await tester.tap(button('Pular'));
    expect(skips, 1);
  });

  testWidgets('no "Pular" without onSkip', (tester) async {
    await pump(tester, withSkip: false);
    expect(find.text('Pular'), findsNothing);
  });

  testWidgets('title is a header; body scrolls; buttons call back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    expect(
      tester.getSemantics(find.text('Sua sequência cresce com você')),
      matchesSemantics(label: 'Sua sequência cresce com você', isHeader: true),
    );
    expect(
      find.ancestor(
        of: find.textContaining('Cada dia cumprido'),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
    await tester.tap(button('Continuar'));
    await tester.tap(button('Agora não'));
    expect((primary, secondary), (1, 1));
    semantics.dispose();
  });

  testWidgets('buttons are pinned outside the scroll view, in SafeArea', (
    tester,
  ) async {
    await pump(tester);
    for (final label in ['Continuar', 'Agora não']) {
      expect(
        find.ancestor(
          of: button(label),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );
      expect(
        find.ancestor(of: button(label), matching: find.byType(SafeArea)),
        findsOneWidget,
      );
    }
  });

  testWidgets('360 × 640 at 2× text: no overflow, buttons visible, body '
      'reachable by scrolling', (tester) async {
    setScreen(tester, textScale: 2);
    await pump(tester);

    expect(tester.takeException(), isNull);
    for (final label in ['Continuar', 'Agora não', 'Pular']) {
      expect(isOnScreen(tester, button(label)), isTrue, reason: label);
    }
    final body = find.textContaining('Cada dia cumprido');
    await tester.dragUntilVisible(
      body,
      find.byType(SingleChildScrollView),
      const Offset(0, -200),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('every button is at least 48 dp', (tester) async {
    await pump(tester);
    for (final label in ['Continuar', 'Agora não', 'Pular']) {
      final size = tester.getSize(button(label));
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
