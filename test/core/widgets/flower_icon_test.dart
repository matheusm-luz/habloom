import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(child: child),
    ),
  );

  Finder paintOf(Finder icon) =>
      find.descendant(of: icon, matching: find.byType(CustomPaint));

  testWidgets('paints a 22×22 flower by default', (tester) async {
    await pump(tester, const FlowerIcon());
    expect(tester.getSize(find.byType(FlowerIcon)), const Size.square(22));
    expect(
      paintOf(find.byType(FlowerIcon)),
      paints
        ..circle(color: AppColors.logoPetal)
        ..circle(color: AppColors.flameDeep, style: PaintingStyle.stroke),
    );
  });

  testWidgets('takes a size', (tester) async {
    await pump(tester, const FlowerIcon(size: 40));
    expect(tester.getSize(find.byType(FlowerIcon)), const Size.square(40));
  });

  testWidgets('is excluded from semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const FlowerIcon());
    expect(
      find.descendant(
        of: find.byType(FlowerIcon),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('HabloomLogo uses it and announces "Habloom" once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const HabloomLogo());
    expect(
      find.descendant(
        of: find.byType(HabloomLogo),
        matching: find.byType(FlowerIcon),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Habloom'), findsOneWidget);
    handle.dispose();
  });
}
