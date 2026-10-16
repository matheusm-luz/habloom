import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_arb_parity.dart';

void main() {
  group('arbKeyDiff', () {
    test('is empty when both files have the same keys', () {
      final diff = arbKeyDiff({'a': 'A', 'b': 'B'}, {'b': 'B', 'a': 'A'});
      expect(diff.isEmpty, isTrue);
      expect(diff.missingInEn, isEmpty);
      expect(diff.missingInPt, isEmpty);
    });

    test('reports keys missing in en', () {
      final diff = arbKeyDiff({'a': 'A', 'b': 'B'}, {'a': 'A'});
      expect(diff.isEmpty, isFalse);
      expect(diff.missingInEn, ['b']);
      expect(diff.missingInPt, isEmpty);
    });

    test('reports keys missing in pt', () {
      final diff = arbKeyDiff({'a': 'A'}, {'a': 'A', 'c': 'C'});
      expect(diff.missingInEn, isEmpty);
      expect(diff.missingInPt, ['c']);
    });

    test('ignores @@locale, @key metadata and nested placeholders', () {
      final diff = arbKeyDiff(
        {
          '@@locale': 'pt',
          'greeting': 'Olá, {name}',
          '@greeting': {
            'description': 'Greeting',
            'placeholders': {
              'name': {'type': 'String'},
            },
          },
        },
        {'@@locale': 'en', 'greeting': 'Hi, {name}'},
      );
      expect(diff.isEmpty, isTrue);
    });

    test('describes the mismatch readably', () {
      final diff = arbKeyDiff({'a': 'A'}, {'b': 'B'});
      expect(diff.describe(), contains('app_en.arb is missing: a'));
      expect(diff.describe(), contains('app_pt.arb is missing: b'));
    });
  });

  test('the real ARB files have the same keys', () {
    Map<String, Object?> read(String path) =>
        jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

    final diff = arbKeyDiff(
      read('lib/l10n/app_pt.arb'),
      read('lib/l10n/app_en.arb'),
    );
    expect(diff.isEmpty, isTrue, reason: diff.describe());
  });
}
