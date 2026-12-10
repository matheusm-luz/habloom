// Generator, not a test: `flutter test tool/store` writes the Play Store
// phone screenshots (spec 009, AC14) to
// `store/android/<locale>/images/phone_screenshots/N.png`. It lives outside
// `test/`, so `flutter test` and CI never rewrite committed files. Re-run it
// after a visible change to one of the six screens, check every image by
// eye, and commit.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/features/habits/domain/habit.dart';
import 'package:habloom/features/habits/presentation/habit_form_screen.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';

import '../../test/helpers/app_fonts.dart';
import '../../test/helpers/fake_clock.dart';
import '../../test/helpers/pump_app.dart';
import '../../test/helpers/test_database.dart';
import 'sample_data.dart';

/// 1080 × 1920 px: 393 × 698 dp at 2.75×, a common 9:16 phone.
const _physical = Size(1080, 1920);
const _pixelRatio = 2.75;

/// Writes the whole screen as [path]: the root layer, in physical pixels.
/// Lets animations (charts, progress rings) finish first.
Future<void> _capture(WidgetTester tester, String path) async {
  // flutter_test draws elevation as a solid outline; the store wants real
  // shadows (turned on in `open`). The flag is restored before the test
  // ends, as flutter_test requires.
  try {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settle(tester);
    await _write(tester, path);
  } finally {
    debugDisableShadows = true;
  }
}

Future<void> _write(WidgetTester tester, String path) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & _physical);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  for (final (folder, locale) in [
    ('pt-BR', const Locale('pt', 'BR')),
    ('en-US', const Locale('en', 'US')),
  ]) {
    final pt = locale.languageCode == 'pt';
    final dir = 'store/android/$folder/images/phone_screenshots';

    /// The app with the sample data, on Today (or the onboarding when
    /// [onboarding] is true). Returns the router and the sample habits.
    Future<(GoRouter, List<Habit>)> open(
      WidgetTester tester, {
      bool onboarding = false,
    }) async {
      // Real shadows from the first frame; `_capture` restores the flag.
      debugDisableShadows = false;
      tester.view
        ..physicalSize = _physical
        ..devicePixelRatio = _pixelRatio;
      addTearDown(tester.view.reset);
      await tester.runAsync(loadAppFonts);
      final db = createTestDatabase();
      // A fresh install shows the onboarding only with no habits stored.
      final habits = onboarding
          ? const <Habit>[]
          : await tester.runAsync(
              () => seedSampleData(db, locale.languageCode),
            );
      final container = await pumpHabloomApp(
        tester,
        deviceLocale: locale,
        database: db,
        clock: FakeClock(screenshotNow),
        onboarding: onboarding ? null : const OnboardingDone(),
      );
      await settle(tester);
      return (container.read(routerProvider), habits!);
    }

    group(folder, () {
      testWidgets('1: Today', (tester) async {
        await open(tester);
        await _capture(tester, '$dir/1.png');
      });

      testWidgets('2: habit detail', (tester) async {
        final (router, habits) = await open(tester);
        unawaited(router.push(AppRoutes.habitDetail(habits[1].id)));
        await settle(tester);
        await _capture(tester, '$dir/2.png');
      });

      testWidgets('3: Agenda garden', (tester) async {
        await open(tester);
        await tester.tap(find.text('Agenda').last);
        await settle(tester);
        await _capture(tester, '$dir/3.png');
      });

      testWidgets('4: Metrics', (tester) async {
        await open(tester);
        await tester.tap(find.text(pt ? 'Métricas' : 'Metrics').last);
        await settle(tester);
        await _capture(tester, '$dir/4.png');
      });

      testWidgets('5: new habit with a reminder', (tester) async {
        final (router, _) = await open(tester);
        unawaited(router.push(AppRoutes.newHabit));
        await settle(tester);
        await tester.enterText(
          find.byType(TextField).first,
          pt ? 'Alongar 5 minutos' : 'Stretch 5 minutes',
        );
        await settle(tester);
        final form = find
            .descendant(
              of: find.byType(HabitFormScreen),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.byType(Switch),
          100,
          scrollable: form,
        );
        await tester.ensureVisible(find.byType(Switch));
        await settle(tester);
        await tester.tap(find.byType(Switch));
        await settle(tester);
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
        await _capture(tester, '$dir/5.png');
      });

      testWidgets('6: onboarding Welcome', (tester) async {
        await open(tester, onboarding: true);
        await _capture(tester, '$dir/6.png');
      });
    });
  }
}
