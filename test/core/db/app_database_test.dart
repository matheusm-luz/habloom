import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('is at schema version 2', () {
    expect(db.schemaVersion, 2);
  });

  test('opens in memory and matches the generated schema', () async {
    await db.validateDatabaseSchema();
  });
}
