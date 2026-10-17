import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habloom/app/locale_resolution.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

class HabloomApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Open the database at startup rather than on first use.
    ref.watch(appDatabaseProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (deviceLocale, _) =>
          resolveAppLocale(deviceLocale),
      debugShowCheckedModeBanner: false,
    );
  }
}
