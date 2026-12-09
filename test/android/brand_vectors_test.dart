import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/brand/brand_vectors.dart';

/// The committed vector drawables are exactly what the generator builds from
/// `FlowerGeometry` (spec 009, AC1, AC3, AC4). If this fails after a
/// geometry or colour change, run `flutter test tool/brand` and commit.
void main() {
  for (final MapEntry(key: name, value: expected) in brandVectors().entries) {
    test('$name is up to date', () {
      final file = File('$drawableDir/$name');
      expect(file.existsSync(), isTrue, reason: '$name is missing');
      expect(file.readAsStringSync(), expected);
    });
  }
}
