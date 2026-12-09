import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/settings/data/package_info_app_info_source.dart';
import 'package:habloom/features/settings/domain/app_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads the installed version name and code', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Habloom',
      packageName: 'app.habloom',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );

    expect(
      await const PackageInfoAppInfoSource().read(),
      const AppVersion('1.0.0', 1),
    );
  });
}
