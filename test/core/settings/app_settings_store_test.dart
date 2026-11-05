import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/settings/app_settings_store.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/test_database.dart';

final class _SequentialIds implements IdGenerator {
  int _next = 0;

  @override
  String newId() => 'id-${_next++}';
}

void main() {
  late AppDatabase db;
  late FakeClock clock;
  late AppSettingsStore store;

  setUp(() {
    db = createTestDatabase();
    clock = FakeClock(DateTime.utc(2026, 11, 3, 12));
    store = AppSettingsStore(db.appSettingsDao, clock, _SequentialIds());
  });
  tearDown(() => db.close());

  test('an unknown key reads null', () async {
    expect(await store.read('missing'), isNull);
    expect(await store.watch('missing').first, isNull);
  });

  test('write then read returns the value', () async {
    await store.write('k', '"v"');

    expect(await store.read('k'), '"v"');
  });

  test('overwrite keeps id and createdAt, bumps updatedAt, one row', () async {
    final first = clock.now();
    await store.write('k', '1');
    clock.advance(const Duration(minutes: 5));
    await store.write('k', '2');

    final row = (await db.select(db.appSettings).get()).single;
    expect(row.id, 'id-0');
    expect(row.key, 'k');
    expect(row.value, '2');
    expect(row.createdAt, first);
    expect(row.updatedAt, first.add(const Duration(minutes: 5)));
    expect(row.deletedAt, isNull);
  });

  test('watch emits null, then the value, then the new value', () async {
    final values = <String?>[];
    final subscription = store.watch('k').listen(values.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await store.write('k', '1');
    await pumpEventQueue();
    await store.write('k', '2');
    await pumpEventQueue();

    expect(values, [null, '1', '2']);
  });

  test('keys are independent', () async {
    await store.write('a', '1');
    await store.write('b', '2');

    expect(await store.read('a'), '1');
    expect(await store.read('b'), '2');
    expect(await db.select(db.appSettings).get(), hasLength(2));
  });
}
