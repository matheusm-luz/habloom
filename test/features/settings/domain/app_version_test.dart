import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/domain/app_version.dart';

void main() {
  test('holds the version name and code', () {
    const version = AppVersion('1.0.0', 1);
    expect(version.name, '1.0.0');
    expect(version.code, 1);
  });

  test('has value equality', () {
    expect(const AppVersion('1.0.0', 1), const AppVersion('1.0.0', 1));
    expect(
      const AppVersion('1.0.0', 1).hashCode,
      const AppVersion('1.0.0', 1).hashCode,
    );
    expect(const AppVersion('1.0.0', 1), isNot(const AppVersion('1.0.0', 2)));
    expect(const AppVersion('1.0.0', 1), isNot(const AppVersion('1.0.1', 1)));
  });

  test('prints readably', () {
    expect(const AppVersion('1.0.0', 1).toString(), 'AppVersion(1.0.0, 1)');
  });
}
