import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/font_licenses.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/features/settings/domain/privacy_policy.dart';
import 'package:habloom/features/settings/presentation/about_screen.dart';
import 'package:habloom/features/settings/presentation/widgets/settings_row.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../helpers/fake_settings.dart';
import '../../../helpers/settings_router.dart';

void main() {
  late FakeAppInfoSource appInfo;
  late RecordingLinkOpener opener;

  setUp(() {
    appInfo = FakeAppInfoSource();
    opener = RecordingLinkOpener();
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    Locale locale = const Locale('pt'),
    bool settle = true,
  }) => pumpSettingsRoute(
    tester,
    initialLocation: AppRoutes.about,
    screen: const AboutScreen(),
    locale: locale,
    appInfo: appInfo,
    linkOpener: opener,
    settle: settle,
  );

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(SettingsRow));

  testWidgets('app bar reads "Sobre o Habloom"', (tester) async {
    await pumpScreen(tester);
    expect(find.widgetWithText(AppBar, 'Sobre o Habloom'), findsOneWidget);
  });

  testWidgets('shows the logo, tagline and version', (tester) async {
    await pumpScreen(tester);
    expect(find.byType(HabloomLogo), findsOneWidget);
    expect(find.text('1% melhor a cada dia'), findsOneWidget);
    expect(find.text('Versão 1.0.0 (1)'), findsOneWidget);
  });

  testWidgets('the policy row opens outside the app with a hint', (
    tester,
  ) async {
    await pumpScreen(tester);
    final policy = tester.widget<SettingsRow>(row('Política de privacidade'));
    expect(policy.kind, SettingsRowKind.external);
    expect(policy.hint, 'Abre no navegador');
    expect(
      find.descendant(
        of: row('Política de privacidade'),
        matching: find.byIcon(LucideIcons.externalLink),
      ),
      findsOneWidget,
    );
  });

  testWidgets('while the version loads its line keeps its height', (
    tester,
  ) async {
    appInfo.gate = Completer<void>();
    await pumpScreen(tester, settle: false);
    await tester.pump();

    expect(find.textContaining('Versão'), findsNothing);
    final loading = tester.getSize(find.byKey(AboutScreen.versionKey)).height;

    appInfo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Versão 1.0.0 (1)'), findsOneWidget);
    expect(tester.getSize(find.byKey(AboutScreen.versionKey)).height, loading);
  });

  testWidgets('on a version error the line is hidden; rows still work', (
    tester,
  ) async {
    appInfo.error = Exception('no package info');
    await pumpScreen(tester);

    expect(find.byKey(AboutScreen.versionKey), findsNothing);
    expect(find.textContaining('Versão'), findsNothing);

    await tester.tap(row('Política de privacidade'));
    await tester.pumpAndSettle();
    expect(opener.opened, [privacyPolicyUrl('pt')]);

    await tester.tap(row('Licenças de código aberto'));
    await tester.pumpAndSettle();
    expect(find.text('stub:licenses'), findsOneWidget);
  });

  testWidgets('in pt-BR the policy opens the pt-BR page', (tester) async {
    await pumpScreen(tester);
    await tester.tap(row('Política de privacidade'));
    await tester.pumpAndSettle();
    expect(opener.opened, [
      Uri.parse('https://matheusm-luz.github.io/habloom-site/privacy/'),
    ]);
  });

  testWidgets('in en-US the policy opens the en-US page', (tester) async {
    await pumpScreen(tester, locale: const Locale('en'));
    await tester.tap(row('Privacy policy'));
    await tester.pumpAndSettle();
    expect(opener.opened, [
      Uri.parse('https://matheusm-luz.github.io/habloom-site/privacy/en/'),
    ]);
  });

  testWidgets('when no app opens the link a snack bar says so', (tester) async {
    opener.result = false;
    await pumpScreen(tester);
    await tester.tap(row('Política de privacidade'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível abrir o link.'), findsOneWidget);
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.textContaining('stub:'), findsNothing);
  });

  testWidgets('a successful open shows no snack bar', (tester) async {
    await pumpScreen(tester);
    await tester.tap(row('Política de privacidade'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('tapping the licenses row opens the licenses', (tester) async {
    await pumpScreen(tester);
    await tester.tap(row('Licenças de código aberto'));
    await tester.pumpAndSettle();
    expect(find.text('stub:licenses'), findsOneWidget);
  });

  testWidgets('the licenses page lists both app fonts (AC8)', (tester) async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    registerFontLicenses();

    await pumpSettingsRoute(
      tester,
      initialLocation: AppRoutes.about,
      screen: const AboutScreen(),
      licenses: const LicensePage(),
      appInfo: appInfo,
      linkOpener: opener,
    );
    await tester.tap(row('Licenças de código aberto'));
    // LicensePage reads the registry and parses the text asynchronously.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }

    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.text('Bricolage Grotesque'), findsOneWidget);
    expect(find.text('DM Sans'), findsOneWidget);
  });

  testWidgets('en-US copy', (tester) async {
    opener.result = false;
    await pumpScreen(tester, locale: const Locale('en'));
    expect(find.widgetWithText(AppBar, 'About Habloom'), findsOneWidget);
    expect(find.text('1% better every day'), findsOneWidget);
    expect(find.text('Version 1.0.0 (1)'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licenses'), findsOneWidget);
    expect(
      tester.widget<SettingsRow>(row('Privacy policy')).hint,
      'Opens in the browser',
    );

    await tester.tap(row('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't open the link."), findsOneWidget);
  });
}
