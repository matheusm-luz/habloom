import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/db/app_database_provider.dart';
import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/features/backup/application/backup_providers.dart';
import 'package:habloom/features/backup/data/drift_backup_store.dart';

import '../../../helpers/fake_backup_files.dart';
import '../../../helpers/fake_clock.dart';
import '../../../helpers/provider_helpers.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = createTestDatabase();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 11, 3, 9))),
        ...fakeBackupOverrides(),
      ],
    );
  });
  tearDown(() => db.close());

  /// The current value, read while listened (the provider auto-disposes).
  Future<DateTime?> lastExport() {
    container.listen(lastExportProvider, (_, _) {});
    return container.read(lastExportProvider.future);
  }

  Future<void> store(String value) => container
      .read(appSettingsStoreProvider)
      .write(lastExportSettingKey, value);

  test('the store is the Drift one and files are faked in tests', () {
    expect(container.read(backupStoreProvider), isA<DriftBackupStore>());
    expect(container.read(backupFilesProvider), isA<FakeBackupFiles>());
  });

  test('lastExport is null with no setting', () async {
    expect(await lastExport(), isNull);
  });

  test('lastExport decodes the stored UTC instant', () async {
    await store('"2026-11-03T12:00:00.000Z"');

    final value = await lastExport();
    expect(value, DateTime.utc(2026, 11, 3, 12));
    expect(value!.isUtc, isTrue);
  });

  for (final malformed in ['not json', '42', '"yesterday"', 'null']) {
    test('lastExport is null for the malformed value $malformed', () async {
      await store(malformed);

      expect(await lastExport(), isNull);
    });
  }

  test('lastExport emits again after a write', () async {
    expect(
      await waitForData(container, lastExportProvider, (v) => v == null),
      isNull,
    );

    await store(encodeLastExport(DateTime.utc(2026, 11, 3, 12)));

    expect(
      await waitForData(container, lastExportProvider, (v) => v != null),
      DateTime.utc(2026, 11, 3, 12),
    );
  });

  test('encodeLastExport writes a JSON string in UTC', () {
    expect(
      encodeLastExport(DateTime.utc(2026, 11, 3, 12)),
      '"2026-11-03T12:00:00.000Z"',
    );
  });
}
