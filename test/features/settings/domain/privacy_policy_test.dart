import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/domain/privacy_policy.dart';

void main() {
  const base = 'https://matheusm-luz.github.io/habloom-site/privacy/';

  test('pt opens the pt-BR policy', () {
    expect(privacyPolicyUrl('pt'), Uri.parse(base));
  });

  test('every other language opens the en-US policy', () {
    for (final code in ['en', 'es', '']) {
      expect(privacyPolicyUrl(code), Uri.parse('${base}en/'), reason: code);
    }
  });
}
