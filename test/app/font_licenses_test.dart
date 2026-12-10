import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/app/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(LicenseRegistry.reset);
  tearDown(LicenseRegistry.reset);

  test('adds the OFL fonts to the licenses list (spec 009, AC8)', () async {
    registerFontLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    final fonts = entries
        .where((entry) => entry.packages.contains('DM Sans'))
        .toList();
    expect(fonts, hasLength(1));
    expect(fonts.single.packages, ['Bricolage Grotesque', 'DM Sans']);
    expect(
      fonts.single.paragraphs.map((p) => p.text).join('\n'),
      contains('SIL OPEN FONT LICENSE'),
    );
  });
}
