import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// No signing secret is ever committed (spec 009, AC12).

/// A key.properties line: `storePassword=` or `keyPassword=` at the start of
/// a line, followed by a value. The release guide shows the format with
/// `<placeholders>`; build.gradle.kts assigns them from `keystoreProperties`,
/// which is not a secret.
final _passwordAssignment = RegExp(
  r'^\s*(storePassword|keyPassword)\s*=\s*(?!<|keystoreProperties\.)\S',
  multiLine: true,
);

void main() {
  late List<String> tracked;

  test('the password pattern finds secrets, not placeholders or code', () {
    expect(_passwordAssignment.hasMatch('storePassword=hunter2'), isTrue);
    expect(_passwordAssignment.hasMatch('a=1\nkeyPassword = s3cret'), isTrue);
    expect(_passwordAssignment.hasMatch('storePassword=<password>'), isFalse);
    expect(_passwordAssignment.hasMatch('storePassword='), isFalse);
    expect(
      _passwordAssignment.hasMatch(
        '  keyPassword = keystoreProperties.getProperty("keyPassword")',
      ),
      isFalse,
    );
    expect(
      _passwordAssignment.hasMatch('`storePassword=` followed by a value'),
      isFalse,
    );
  });

  setUpAll(() async {
    final result = await Process.run('git', ['ls-files', '-z']);
    expect(result.exitCode, 0, reason: '${result.stderr}');
    tracked = (result.stdout as String)
        .split('\u0000')
        .where((path) => path.isNotEmpty)
        .toList();
  });

  test('git tracks files (sanity check)', () {
    expect(tracked, contains('pubspec.yaml'));
  });

  test('no keystore or key.properties is tracked', () {
    final secrets = tracked.where((path) {
      final name = path.split('/').last.toLowerCase();
      return name.endsWith('.jks') ||
          name.endsWith('.keystore') ||
          name == 'key.properties';
    });
    expect(secrets, isEmpty);
  });

  test('no tracked file holds a store or key password', () {
    final offenders = <String>[];
    for (final path in tracked) {
      final file = File(path);
      if (!file.existsSync()) continue;
      final String text;
      try {
        text = file.readAsStringSync();
      } on FileSystemException {
        continue; // Binary file.
      }
      if (_passwordAssignment.hasMatch(text)) offenders.add(path);
    }
    expect(offenders, isEmpty);
  });
}
