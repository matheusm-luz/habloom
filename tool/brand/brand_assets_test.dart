// Generator, not a test: `flutter test tool/brand` writes the Android brand
// assets and the store graphics (spec 009). It lives outside `test/`, so
// `flutter test` and CI never rewrite committed files. Re-run it after
// changing `FlowerGeometry`, the theme colours or the tagline, and commit the
// result.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/app_theme.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

import '../../test/helpers/app_fonts.dart';
import 'brand_vectors.dart';

const _res = 'android/app/src/main/res';
const _store = 'store/android';

/// Renders [child] at [size] logical pixels (device pixel ratio 1) and
/// writes it to [path] as a PNG.
Future<void> _render(
  WidgetTester tester,
  Widget child,
  Size size,
  String path,
) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  final boundary = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Theme(
        data: buildAppTheme(),
        child: RepaintBoundary(
          key: boundary,
          child: SizedBox.fromSize(size: size, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _write(tester, boundary, path);
}

Future<void> _write(
  WidgetTester tester,
  GlobalKey boundary,
  String path,
) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await render.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// The flower on the brand green, full bleed (legacy launcher, store icon).
Widget _icon(double size) => ColoredBox(
  color: AppColors.primary,
  child: Center(child: FlowerIcon(size: size)),
);

/// The feature graphic: the flower, the "Habloom" wordmark and the tagline.
Widget _featureGraphic(AppLocalizations l10n) => ColoredBox(
  color: AppColors.background,
  child: Center(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FlowerIcon(size: 240),
        const SizedBox(width: AppSpacing.xl),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.appTitle,
              style: const TextStyle(
                fontFamily: 'BricolageGrotesque',
                fontSize: 120,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: AppColors.primary,
              ),
            ),
            Text(
              l10n.aboutTagline,
              style: const TextStyle(
                fontFamily: 'DMSans',
                fontSize: 44,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

void main() {
  test('writes the vector drawables', () {
    for (final MapEntry(key: name, value: xml) in brandVectors().entries) {
      File('$drawableDir/$name').writeAsStringSync(xml);
    }
  });

  testWidgets('writes the legacy launcher icons and the store icon', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await tester.runAsync(loadAppFonts);
    for (final (density, px) in [
      ('mdpi', 48.0),
      ('hdpi', 72.0),
      ('xhdpi', 96.0),
      ('xxhdpi', 144.0),
      ('xxxhdpi', 192.0),
    ]) {
      await _render(
        tester,
        _icon(px),
        Size.square(px),
        '$_res/mipmap-$density/ic_launcher.png',
      );
    }
    await _render(
      tester,
      _icon(512),
      const Size.square(512),
      '$_store/icon_512.png',
    );
  });

  for (final (folder, locale) in [
    ('pt-BR', const Locale('pt')),
    ('en-US', const Locale('en')),
  ]) {
    testWidgets('writes the $folder feature graphic', (tester) async {
      addTearDown(tester.view.reset);
      await tester.runAsync(loadAppFonts);
      await _render(
        tester,
        _featureGraphic(lookupAppLocalizations(locale)),
        const Size(1024, 500),
        '$_store/$folder/images/feature_graphic.png',
      );
    });
  }
}
