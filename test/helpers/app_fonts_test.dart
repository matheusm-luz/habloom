import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_fonts.dart';

double _width(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('after loadAppFonts the app fonts and icons render', () async {
    await loadAppFonts();

    const size = 20.0;
    final bricolage = _width(
      'Habloom',
      const TextStyle(fontFamily: 'BricolageGrotesque', fontSize: size),
    );
    final testFont = _width(
      'Habloom',
      const TextStyle(fontFamily: 'FlutterTest', fontSize: size),
    );
    expect(bricolage, isNot(closeTo(testFont, 0.5)));

    final dmSans = _width(
      'Habloom',
      const TextStyle(fontFamily: 'DMSans', fontSize: size),
    );
    expect(dmSans, isNot(closeTo(testFont, 0.5)));
    expect(dmSans, isNot(closeTo(bricolage, 0.01)));

    const icon = LucideIcons.flower;
    final glyph = _width(
      String.fromCharCode(icon.codePoint),
      TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: size,
      ),
    );
    expect(glyph, greaterThan(0));
  });
}
