import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/locale_resolution.dart';

void main() {
  for (final (device, expected) in [
    (const Locale('pt', 'BR'), const Locale('pt')),
    (const Locale('pt', 'PT'), const Locale('pt')),
    (const Locale('en', 'US'), const Locale('en')),
    (const Locale('en', 'GB'), const Locale('en')),
    (const Locale('fr', 'FR'), const Locale('pt')),
    (const Locale('es'), const Locale('pt')),
    (null, const Locale('pt')),
  ]) {
    test('device locale $device resolves to $expected', () {
      expect(resolveAppLocale(device), expected);
    });
  }
}
