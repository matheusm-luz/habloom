import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/features/settings/domain/app_info_source.dart';
import 'package:habloom/features/settings/domain/link_opener.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

import 'fake_settings.dart';

/// A route stub: a page that shows [label] only.
class StubPage extends StatelessWidget {
  const new(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(label)));
}

/// Pumps a small router under `/today/settings` that opens
/// [initialLocation] ([AppRoutes.settings] or [AppRoutes.about]) on
/// [screen]. The other settings routes are stub pages (`stub:backup`,
/// `stub:about`, `stub:licenses`), unless [licenses] gives a real page.
///
/// The app locale is [locale]; the version comes from [appInfo] and links go
/// to [linkOpener] (fresh fakes unless given). Returns the router.
Future<GoRouter> pumpSettingsRoute(
  WidgetTester tester, {
  required String initialLocation,
  required Widget screen,
  Widget? licenses,
  Locale locale = const Locale('pt'),
  AppInfoSource? appInfo,
  LinkOpener? linkOpener,
  bool settle = true,
}) async {
  Widget pageFor(String location, String stub) =>
      initialLocation == location ? screen : StubPage(stub);

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.today,
        builder: (context, state) => const StubPage('stub:today'),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) =>
                pageFor(AppRoutes.settings, 'stub:settings'),
            routes: [
              GoRoute(
                path: 'backup',
                builder: (context, state) => const StubPage('stub:backup'),
              ),
              GoRoute(
                path: 'about',
                builder: (context, state) =>
                    pageFor(AppRoutes.about, 'stub:about'),
                routes: [
                  GoRoute(
                    path: 'licenses',
                    builder: (context, state) =>
                        licenses ?? const StubPage('stub:licenses'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: fakeSettingsOverrides(
        appInfo: appInfo,
        linkOpener: linkOpener,
      ),
      child: MaterialApp.router(
        theme: buildAppTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return router;
}
