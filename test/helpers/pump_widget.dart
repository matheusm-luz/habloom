import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// Pumps [child] inside the app theme and localizations, in a [Scaffold],
/// without providers. For leaf widgets that only need theme and strings.
Future<void> pumpLocalized(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('pt'),
  bool disableAnimations = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: buildAppTheme(),
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);
