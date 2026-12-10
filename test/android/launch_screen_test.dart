import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The branded launch screen with no white flash (spec 009, AC3).
void main() {
  const res = 'android/app/src/main/res';

  String read(String path) => File('$res/$path').readAsStringSync();

  /// The `<style name="[name]">` element of [xml].
  String style(String xml, String name) {
    final match = RegExp(
      '<style name="$name"'
      r'[\s\S]*?</style>',
    ).firstMatch(xml);
    expect(match, isNotNull, reason: 'style $name');
    return match![0]!;
  }

  String item(String name, String value) => '<item name="$name">$value</item>';

  for (final folder in ['drawable', 'drawable-v21']) {
    test('$folder/launch_background.xml layers the background and flower', () {
      final xml = read('$folder/launch_background.xml');
      expect(xml, contains('<layer-list'));
      expect(xml, contains('android:drawable="@color/habloom_background"'));
      final flower = RegExp('<item[^>]*@drawable/launch_flower[^>]*/>')
          .firstMatch(xml)?[0];
      expect(flower, isNotNull);
      expect(flower, contains('android:width="160dp"'));
      expect(flower, contains('android:height="160dp"'));
      expect(flower, contains('android:gravity="center"'));
      expect(
        xml.indexOf('habloom_background'),
        lessThan(xml.indexOf('launch_flower')),
      );
    });
  }

  test('Android 12+ splash uses the brand colours and the foreground', () {
    final launch = style(read('values-v31/styles.xml'), 'LaunchTheme');
    expect(
      launch,
      contains(
        item(
          'android:windowSplashScreenBackground',
          '@color/habloom_background',
        ),
      ),
    );
    expect(
      launch,
      contains(
        item(
          'android:windowSplashScreenAnimatedIcon',
          '@drawable/ic_launcher_foreground',
        ),
      ),
    );
    expect(
      launch,
      contains(
        item(
          'android:windowSplashScreenIconBackgroundColor',
          '@color/ic_launcher_background',
        ),
      ),
    );
  });

  for (final folder in ['values', 'values-v31']) {
    test('$folder NormalTheme paints the app background', () {
      expect(
        style(read('$folder/styles.xml'), 'NormalTheme'),
        contains(item('android:windowBackground', '@color/habloom_background')),
      );
    });
  }

  test('there is no dark launch theme', () {
    expect(File('$res/values-night/styles.xml').existsSync(), isFalse);
  });

  test('no splash screen library is needed', () {
    expect(
      File('android/app/build.gradle.kts').readAsStringSync(),
      isNot(contains('core-splashscreen')),
    );
  });
}
