import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/features/habits/presentation/widgets/check_toggle.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_widget.dart';

void main() {
  var toggles = 0;

  setUp(() => toggles = 0);

  Widget app({required bool checked, bool disableAnimations = false}) =>
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Scaffold(
            body: Center(
              child: CheckToggle(
                checked: checked,
                habitName: 'Ler',
                onToggle: () => toggles++,
              ),
            ),
          ),
        ),
      );

  BoxDecoration circle(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(
                find.descendant(
                  of: find.byType(CheckToggle),
                  matching: find.byType(AnimatedContainer),
                ),
              )
              .decoration!
          as BoxDecoration;

  testWidgets('has a 48x48 target', (tester) async {
    await tester.pumpWidget(app(checked: false));
    final size = tester.getSize(find.byType(CheckToggle));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('unchecked: outline, no check icon', (tester) async {
    await tester.pumpWidget(app(checked: false));
    expect(find.byIcon(LucideIcons.check), findsNothing);
    final decoration = circle(tester);
    expect((decoration.border! as Border).top.color, AppColors.checkOutline);
    expect(decoration.color, AppColors.surface);
  });

  testWidgets('checked: filled with a check icon', (tester) async {
    await tester.pumpWidget(app(checked: true));
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(circle(tester).color, AppColors.primary);
  });

  testWidgets('semantics: toggle button with label and state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(checked: false));
    expect(
      tester.getSemantics(find.byType(CheckToggle)),
      matchesSemantics(
        label: 'Marcar como feito: Ler',
        isButton: true,
        hasCheckedState: true,
        hasTapAction: true,
      ),
    );

    await tester.pumpWidget(app(checked: true));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(CheckToggle)),
      matchesSemantics(
        label: 'Desmarcar: Ler',
        isButton: true,
        hasCheckedState: true,
        isChecked: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a tap toggles once with a light haptic', (tester) async {
    final haptics = recordHaptics(tester);
    await tester.pumpWidget(app(checked: false));
    await tester.tap(find.byType(CheckToggle));
    await tester.pump();
    expect(toggles, 1);
    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('with animations disabled the change shows at once', (
    tester,
  ) async {
    await tester.pumpWidget(app(checked: false, disableAnimations: true));
    await tester.pumpWidget(app(checked: true, disableAnimations: true));
    expect(circle(tester).color, AppColors.primary);
  });

  testWidgets('animates the change otherwise', (tester) async {
    await tester.pumpWidget(app(checked: false));
    await tester.pumpWidget(app(checked: true));
    await tester.pump(const Duration(milliseconds: 16));
    final mid = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(AnimatedContainer),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((mid.decoration as BoxDecoration).color, isNot(AppColors.primary));
    await tester.pumpAndSettle();
  });

  group('CheckCircle', () {
    BoxDecoration decoration(WidgetTester tester) =>
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: find.byType(CheckCircle),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration;

    testWidgets('checked: filled primary with the check icon', (tester) async {
      await pumpLocalized(tester, const CheckCircle(checked: true));
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      expect(decoration(tester).color, AppColors.primary);
    });

    testWidgets('unchecked: the empty outline', (tester) async {
      await pumpLocalized(tester, const CheckCircle(checked: false));
      expect(find.byIcon(LucideIcons.check), findsNothing);
      expect(decoration(tester).color, AppColors.surface);
      expect(
        (decoration(tester).border! as Border).top.color,
        AppColors.checkOutline,
      );
    });

    testWidgets('muted: the lighter outline', (tester) async {
      await pumpLocalized(
        tester,
        const CheckCircle(checked: false, muted: true),
      );
      expect(
        (decoration(tester).border! as Border).top.color,
        AppColors.outlineStrong,
      );
    });

    testWidgets('CheckToggle wraps it', (tester) async {
      await tester.pumpWidget(app(checked: true));
      expect(
        find.descendant(
          of: find.byType(CheckToggle),
          matching: find.byType(CheckCircle),
        ),
        findsOneWidget,
      );
    });
  });
}
