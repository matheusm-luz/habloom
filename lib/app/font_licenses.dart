import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The bundled fonts' license text (both are SIL Open Font License 1.1).
const String fontLicensesAsset = 'assets/fonts/OFL.txt';

/// Adds the app fonts to Flutter's licenses list (About › Licenças de código
/// aberto). The OFL requires the license to ship with the fonts. Call once,
/// at start-up.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Bricolage Grotesque',
      'DM Sans',
    ], await rootBundle.loadString(fontLicensesAsset));
  });
}
