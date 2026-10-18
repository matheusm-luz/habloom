import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';

import 'generated/default/generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('migrates from v1 to v2 and matches the v2 schema', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 2);
  });

  test(
    'a v1 database opened by the v2 app has an empty habits table',
    () async {
      final schema = await verifier.schemaAt(1);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      await db.validateDatabaseSchema();
      expect(await db.select(db.habits).get(), isEmpty);
      expect(
        await db.customSelect('PRAGMA user_version').getSingle(),
        isA<QueryRow>().having((r) => r.read<int>('user_version'), 'v', 2),
      );
    },
  );
}
