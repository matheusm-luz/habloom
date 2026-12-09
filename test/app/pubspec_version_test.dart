import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `pubspec.yaml` `version` is `MAJOR.MINOR.PATCH+CODE`; Flutter maps it to
/// Android's `versionName` and `versionCode` (spec 009, AC11). See
/// docs/release/android-release.md for the bump policy.
void main() {
  final version = RegExp(
    r'^version:\s*(\S+)\s*$',
    multiLine: true,
  ).firstMatch(File('pubspec.yaml').readAsStringSync())?.group(1);

  test('has the MAJOR.MINOR.PATCH+CODE shape', () {
    expect(version, matches(RegExp(r'^\d+\.\d+\.\d+\+\d+$')));
  });

  test('is the first release, 1.0.0+1', () {
    expect(version, '1.0.0+1');
  });
}
