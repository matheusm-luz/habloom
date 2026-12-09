import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/theme/app_colors.dart';

import '../helpers/png_size.dart';

/// The launcher icon and its colours (spec 009, AC1).
void main() {
  const res = 'android/app/src/main/res';

  String read(String path) => File('$res/$path').readAsStringSync();

  group('adaptive icon', () {
    final icon = read('mipmap-anydpi-v26/ic_launcher.xml');

    test('has the green background and both flower layers', () {
      expect(icon, contains('<adaptive-icon'));
      expect(
        icon,
        contains(
          '<background android:drawable="@color/ic_launcher_background"/>',
        ),
      );
      expect(
        icon,
        contains(
          '<foreground android:drawable="@drawable/ic_launcher_foreground"/>',
        ),
      );
      expect(
        icon,
        contains(
          '<monochrome android:drawable="@drawable/ic_launcher_monochrome"/>',
        ),
      );
    });

    test('there is no round icon', () {
      final names = Directory(res)
          .listSync(recursive: true)
          .map((entry) => entry.path.replaceAll(r'\', '/').split('/').last);
      expect(
        names.where((name) => name.startsWith('ic_launcher_round')),
        isEmpty,
      );
      expect(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        isNot(contains('roundIcon')),
      );
    });
  });

  test('the manifest names the app "Habloom" with the launcher icon', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="Habloom"'));
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
  });

  group('colors.xml matches the theme tokens', () {
    final colors = read('values/colors.xml');

    String? color(String name) =>
        RegExp('<color name="$name">#([0-9A-Fa-f]{6})</color>')
            .firstMatch(colors)
            ?.group(1)
            ?.toUpperCase();

    String rgb(Color c) => (c.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();

    test('habloom_background == AppColors.background', () {
      expect(color('habloom_background'), rgb(AppColors.background));
    });

    test('ic_launcher_background == AppColors.primary', () {
      expect(color('ic_launcher_background'), rgb(AppColors.primary));
    });
  });

  test('R8 keeps the notification icon', () {
    expect(read('raw/keep.xml'), contains('@drawable/ic_stat_habloom'));
  });

  group('legacy PNG icons (AC2)', () {
    for (final (density, px) in [
      ('mdpi', 48),
      ('hdpi', 72),
      ('xhdpi', 96),
      ('xxhdpi', 144),
      ('xxxhdpi', 192),
    ]) {
      test('mipmap-$density/ic_launcher.png is $px × $px', () {
        final size = pngSize('$res/mipmap-$density/ic_launcher.png');
        expect(size, (width: px, height: px));
      });
    }
  });
}
