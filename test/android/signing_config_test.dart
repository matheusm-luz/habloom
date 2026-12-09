import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the release identity and signing in `android/app/build.gradle.kts`
/// (spec 009, AC10, AC11). The application id is final after the first Play
/// upload; release builds never fall back to the debug key.
void main() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();

  test('namespace and application id are app.habloom', () {
    expect(gradle, contains('namespace = "app.habloom"'));
    expect(gradle, contains('applicationId = "app.habloom"'));
  });

  test('version name and code come from pubspec.yaml', () {
    expect(gradle, contains('versionCode = flutter.versionCode'));
    expect(gradle, contains('versionName = flutter.versionName'));
  });

  group('release signing (AC10)', () {
    /// The body of the `release { ... }` block inside `buildTypes`.
    String releaseBuildType() {
      final start = gradle.indexOf('buildTypes {');
      expect(start, isNot(-1));
      final release = gradle.indexOf('release {', start);
      expect(release, isNot(-1));
      var depth = 0;
      for (var i = gradle.indexOf('{', release); i < gradle.length; i++) {
        if (gradle[i] == '{') depth++;
        if (gradle[i] == '}' && --depth == 0) {
          return gradle.substring(release, i + 1);
        }
      }
      fail('unbalanced release block');
    }

    test('the release build type never uses the debug key', () {
      expect(releaseBuildType(), isNot(contains('getByName("debug")')));
      expect(
        releaseBuildType(),
        contains('signingConfigs.getByName("release")'),
      );
    });

    test('reads key.properties and creates a release signing config', () {
      expect(gradle, contains('rootProject.file("key.properties")'));
      expect(gradle, contains('create("release")'));
      for (final key in [
        'storeFile',
        'storePassword',
        'keyAlias',
        'keyPassword',
      ]) {
        expect(gradle, contains('getProperty("$key")'), reason: key);
      }
    });

    test('a release task without key.properties fails with the guide path', () {
      expect(gradle, contains('gradle.taskGraph.whenReady'));
      expect(
        gradle,
        contains(
          'Release signing is not configured: see docs/release/android-release.md',
        ),
      );
    });
  });

  group('.gitignore (AC12)', () {
    final ignored = File('.gitignore')
        .readAsLinesSync()
        .map((line) => line.trim())
        .toSet();

    for (final pattern in ['android/key.properties', '*.jks', '*.keystore']) {
      test('ignores $pattern', () {
        expect(ignored, contains(pattern));
      });
    }
  });
}
