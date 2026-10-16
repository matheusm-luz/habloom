import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/app.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';

import 'test_database.dart';

/// The "now" every widget test sees unless it passes its own.
final defaultTestNow = DateTime(2026, 10, 15, 9);

/// Pumps [HabloomApp] with an in-memory database, a [FixedClock] and the
/// given device locale (pt-BR by default), and waits for it to settle.
///
/// Returns the [ProviderContainer] so tests can inspect providers.
Future<ProviderContainer> pumpHabloomApp(
  WidgetTester tester, {
  Locale deviceLocale = const Locale('pt', 'BR'),
  DateTime? now,
  AppDatabase? database,
}) async {
  final db = database ?? createTestDatabase();
  addTearDown(() => tester.runAsync(db.close));

  tester.platformDispatcher.localesTestValue = [deviceLocale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FixedClock(now ?? defaultTestNow)),
      ],
      child: const HabloomApp(),
    ),
  );
  await tester.pumpAndSettle();

  return ProviderScope.containerOf(tester.element(find.byType(HabloomApp)));
}
