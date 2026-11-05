import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/backup/domain/backup_codec.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_parse_result.dart';

import '../../../helpers/backup_fixtures.dart';

/// The sample document encoded and decoded back to a mutable JSON map.
Map<String, Object?> sampleJson() =>
    jsonDecode(BackupCodec.encode(sampleBackupDocument()))
        as Map<String, Object?>;

List<Object?> _list(Map<String, Object?> json, String key) =>
    json[key]! as List<Object?>;

/// The first habit row of [json].
Map<String, Object?> firstHabit(Map<String, Object?> json) =>
    _list(json, 'habits').first! as Map<String, Object?>;

/// The first check-in row of [json].
Map<String, Object?> firstCheckIn(Map<String, Object?> json) =>
    _list(json, 'checkIns').first! as Map<String, Object?>;

BackupParseResult parseJson(Object? json) =>
    BackupCodec.parse(jsonEncode(json));

const corrupt = BackupRejected(BackupParseError.corrupt);
const notABackup = BackupRejected(BackupParseError.notABackup);
const newerVersion = BackupRejected(BackupParseError.newerVersion);

void main() {
  group('encode', () {
    final document = BackupDocument(
      exportedAt: sampleExportedAt,
      habits: [
        backupHabit(id: 'active', reminderTime: const LocalTime(7, 30)),
        backupHabit(
          id: 'archived',
          name: 'Correr',
          iconKey: 'not-a-known-icon',
          scheduleType: 'weekdays',
          weekdaysMask: 21,
          startDate: LocalDate(2026, 9, 5),
          sortOrder: 1,
          archivedAt: DateTime.utc(2026, 10, 2, 3, 4, 5, 678),
        ),
        backupHabit(
          id: 'deleted',
          sortOrder: 2,
          deletedAt: DateTime.utc(2026, 10, 3),
        ),
      ],
      checkIns: [
        backupCheckIn(
          id: 'live',
          habitId: 'active',
          date: LocalDate(2026, 10, 14),
          completedAt: DateTime.utc(2026, 10, 14, 22, 1),
        ),
        backupCheckIn(
          id: 'gone',
          habitId: 'active',
          date: LocalDate(2026, 10, 15),
          deletedAt: DateTime.utc(2026, 10, 16),
        ),
      ],
    );
    final json = jsonDecode(BackupCodec.encode(document)) as Map;

    test('writes the envelope', () {
      expect(json['format'], 'habloom-backup');
      expect(json['version'], 1);
      expect(json['exportedAt'], '2026-11-03T12:00:00.000Z');
      expect(json['settings'], <String, Object?>{});
      expect(json.keys, [
        'format',
        'version',
        'exportedAt',
        'habits',
        'checkIns',
        'settings',
      ]);
    });

    test('writes every habit column with its exact key', () {
      final habits = json['habits'] as List;

      expect(habits, [
        {
          'id': 'active',
          'createdAt': '2026-10-01T11:00:00.000Z',
          'updatedAt': '2026-10-01T11:00:00.000Z',
          'deletedAt': null,
          'name': 'Ler',
          'iconKey': 'reading',
          'scheduleType': 'daily',
          'weekdaysMask': 127,
          'startDate': '2026-10-01',
          'sortOrder': 0,
          'archivedAt': null,
          'reminderTime': '07:30',
        },
        {
          'id': 'archived',
          'createdAt': '2026-10-01T11:00:00.000Z',
          'updatedAt': '2026-10-01T11:00:00.000Z',
          'deletedAt': null,
          'name': 'Correr',
          'iconKey': 'not-a-known-icon',
          'scheduleType': 'weekdays',
          'weekdaysMask': 21,
          'startDate': '2026-09-05',
          'sortOrder': 1,
          'archivedAt': '2026-10-02T03:04:05.678Z',
          'reminderTime': null,
        },
        {
          'id': 'deleted',
          'createdAt': '2026-10-01T11:00:00.000Z',
          'updatedAt': '2026-10-01T11:00:00.000Z',
          'deletedAt': '2026-10-03T00:00:00.000Z',
          'name': 'Ler',
          'iconKey': 'reading',
          'scheduleType': 'daily',
          'weekdaysMask': 127,
          'startDate': '2026-10-01',
          'sortOrder': 2,
          'archivedAt': null,
          'reminderTime': null,
        },
      ]);
    });

    test('writes every check-in column with its exact key', () {
      final checkIns = json['checkIns'] as List;

      expect(checkIns, [
        {
          'id': 'live',
          'createdAt': '2026-10-01T11:00:00.000Z',
          'updatedAt': '2026-10-01T11:00:00.000Z',
          'deletedAt': null,
          'habitId': 'active',
          'date': '2026-10-14',
          'completedAt': '2026-10-14T22:01:00.000Z',
        },
        {
          'id': 'gone',
          'createdAt': '2026-10-01T11:00:00.000Z',
          'updatedAt': '2026-10-01T11:00:00.000Z',
          'deletedAt': '2026-10-16T00:00:00.000Z',
          'habitId': 'active',
          'date': '2026-10-15',
          'completedAt': '2026-10-01T11:00:00.000Z',
        },
      ]);
    });

    test('writes local instants as UTC with milliseconds', () {
      final local = DateTime(2026, 11, 3, 9, 0, 0, 0, 999);
      final text = BackupCodec.encode(
        BackupDocument(exportedAt: local, habits: const [], checkIns: const []),
      );
      final exportedAt = (jsonDecode(text) as Map)['exportedAt'] as String;

      expect(exportedAt, endsWith('Z'));
      expect(exportedAt, matches(RegExp(r'\.\d{3}Z$')));
      expect(
        DateTime.parse(exportedAt),
        local.toUtc().copyWith(microsecond: 0),
      );
    });

    test('indents the output', () {
      final text = BackupCodec.encode(document);

      expect(text, startsWith('{\n  "format": "habloom-backup",\n'));
    });

    test('an empty document has empty lists', () {
      final text = BackupCodec.encode(
        BackupDocument(
          exportedAt: sampleExportedAt,
          habits: const [],
          checkIns: const [],
        ),
      );
      final empty = jsonDecode(text) as Map;

      expect(empty['habits'], isEmpty);
      expect(empty['checkIns'], isEmpty);
    });

    test('parse(encode(document)) yields the same records', () {
      expect(
        BackupCodec.parse(BackupCodec.encode(document)),
        BackupParsed(document),
      );
      expect(
        BackupCodec.parse(BackupCodec.encode(sampleBackupDocument())),
        BackupParsed(sampleBackupDocument()),
      );
    });
  });

  group('parse: envelope', () {
    final cases = <String, (String, BackupParseResult)>{
      'an empty string': ('', notABackup),
      'not JSON': ('not json', notABackup),
      'a JSON array': ('[]', notABackup),
      'a JSON number': ('42', notABackup),
      'an object without format': ('{}', notABackup),
      'another format': (
        '{"format": "other", "version": 1, "habits": [], "checkIns": []}',
        notABackup,
      ),
    };
    for (final MapEntry(key: name, value: (source, expected))
        in cases.entries) {
      test('$name → $expected', () {
        expect(BackupCodec.parse(source), expected);
      });
    }

    final versions = <String, (Object?, BackupParseResult)>{
      'version 2': (2, newerVersion),
      'version 0': (0, corrupt),
      'version -1': (-1, corrupt),
      'version "1"': ('1', corrupt),
      'version 1.5': (1.5, corrupt),
      'version null': (null, corrupt),
    };
    for (final MapEntry(key: name, value: (version, expected))
        in versions.entries) {
      test('$name → $expected', () {
        expect(parseJson(sampleJson()..['version'] = version), expected);
      });
    }

    test('a missing version is corrupt', () {
      expect(parseJson(sampleJson()..remove('version')), corrupt);
    });

    for (final key in ['habits', 'checkIns']) {
      test('$key missing is corrupt', () {
        expect(parseJson(sampleJson()..remove(key)), corrupt);
      });
      for (final value in [null, 'x', 1, <String, Object?>{}]) {
        test('$key as $value is corrupt', () {
          expect(parseJson(sampleJson()..[key] = value), corrupt);
        });
      }
    }

    test('a row that is not an object is corrupt', () {
      final json = sampleJson();
      _list(json, 'habits').add('x');
      expect(parseJson(json), corrupt);
    });

    for (final value in [null, 'x', '2026-11-03T12:00:00', 1]) {
      test('exportedAt $value is corrupt', () {
        expect(parseJson(sampleJson()..['exportedAt'] = value), corrupt);
      });
    }

    test('a valid v1 document with empty lists is parsed', () {
      final json = sampleJson()
        ..['habits'] = <Object?>[]
        ..['checkIns'] = <Object?>[];

      expect(
        parseJson(json),
        BackupParsed(
          BackupDocument(
            exportedAt: sampleExportedAt,
            habits: const [],
            checkIns: const [],
          ),
        ),
      );
    });

    final settings = <String, void Function(Map<String, Object?>)>{
      'settings missing': (json) => json.remove('settings'),
      'settings {}': (json) => json['settings'] = <String, Object?>{},
      'settings with content': (json) => json['settings'] = {'x': 1},
      'unknown top-level fields': (json) => json['extra'] = [1, 2],
      'unknown row fields': (json) {
        firstHabit(json)['color'] = 'green';
        firstCheckIn(json)['note'] = 'ok';
      },
    };
    for (final MapEntry(key: name, value: mutate) in settings.entries) {
      test('$name → parsed and ignored', () {
        expect(
          parseJson(sampleJson()..let(mutate)),
          BackupParsed(sampleBackupDocument()),
        );
      });
    }
  });

  group('parse: records', () {
    final cases = <String, void Function(Map<String, Object?>)>{
      // ids
      'habit id missing': (json) => firstHabit(json).remove('id'),
      'habit id empty': (json) => firstHabit(json)['id'] = '',
      'habit id not a string': (json) => firstHabit(json)['id'] = 1,
      'duplicate habit id': (json) {
        final habits = _list(json, 'habits');
        habits.add(
          Map<String, Object?>.of(habits.first! as Map<String, Object?>),
        );
      },
      'check-in id missing': (json) => firstCheckIn(json).remove('id'),
      'check-in id empty': (json) => firstCheckIn(json)['id'] = '',
      'duplicate check-in id': (json) {
        final checkIns = _list(json, 'checkIns');
        final copy = Map<String, Object?>.of(
          checkIns.first! as Map<String, Object?>,
        )..['deletedAt'] = '2026-10-20T11:00:00.000Z';
        checkIns.add(copy);
      },
      // instants
      'instant without zone': (json) =>
          firstHabit(json)['createdAt'] = '2026-10-01T11:00:00.000',
      'instant not a string': (json) =>
          firstHabit(json)['updatedAt'] = 1759316400000,
      'instant unparsable': (json) =>
          firstHabit(json)['createdAt'] = 'yesterday',
      'instant with a bad month': (json) =>
          firstHabit(json)['createdAt'] = '2026-13-01T11:00:00.000Z',
      'instant with a bad hour': (json) =>
          firstHabit(json)['createdAt'] = '2026-10-01T25:00:00.000Z',
      'deletedAt not an instant': (json) => firstHabit(json)['deletedAt'] = 'x',
      'archivedAt not an instant': (json) =>
          firstHabit(json)['archivedAt'] = true,
      'check-in completedAt missing': (json) =>
          firstCheckIn(json).remove('completedAt'),
      'check-in deletedAt not an instant': (json) =>
          firstCheckIn(json)['deletedAt'] = 0,
      // name and icon
      'name empty': (json) => firstHabit(json)['name'] = '',
      'name only spaces': (json) => firstHabit(json)['name'] = '   ',
      'name over 60 chars': (json) => firstHabit(json)['name'] = 'a' * 61,
      'name not a string': (json) => firstHabit(json)['name'] = 7,
      'iconKey empty': (json) => firstHabit(json)['iconKey'] = '',
      'iconKey missing': (json) => firstHabit(json).remove('iconKey'),
      // schedule
      'scheduleType unknown': (json) =>
          firstHabit(json)['scheduleType'] = 'monthly',
      'weekdaysMask 0': (json) => firstHabit(json)
        ..['scheduleType'] = 'weekdays'
        ..['weekdaysMask'] = 0,
      'weekdaysMask 128': (json) => firstHabit(json)
        ..['scheduleType'] = 'weekdays'
        ..['weekdaysMask'] = 128,
      'daily with mask other than 127': (json) => firstHabit(json)
        ..['scheduleType'] = 'daily'
        ..['weekdaysMask'] = 21,
      'weekdays with mask 127': (json) => firstHabit(json)
        ..['scheduleType'] = 'weekdays'
        ..['weekdaysMask'] = 127,
      'weekdaysMask not an int': (json) =>
          firstHabit(json)['weekdaysMask'] = '127',
      // dates
      'startDate malformed': (json) =>
          firstHabit(json)['startDate'] = '2026-10-1',
      'startDate that does not exist': (json) =>
          firstHabit(json)['startDate'] = '2026-02-30',
      'check-in date malformed': (json) =>
          firstCheckIn(json)['date'] = '14/10/2026',
      'check-in date missing': (json) => firstCheckIn(json).remove('date'),
      // order
      'sortOrder negative': (json) => firstHabit(json)['sortOrder'] = -1,
      'sortOrder 1.5': (json) => firstHabit(json)['sortOrder'] = 1.5,
      'sortOrder missing': (json) => firstHabit(json).remove('sortOrder'),
      // reminder
      'reminderTime 7:30': (json) => firstHabit(json)['reminderTime'] = '7:30',
      'reminderTime 24:00': (json) =>
          firstHabit(json)['reminderTime'] = '24:00',
      'reminderTime not a string': (json) =>
          firstHabit(json)['reminderTime'] = 730,
      // check-in references and collisions
      'check-in habitId empty': (json) => firstCheckIn(json)['habitId'] = '',
      'check-in habitId not a string': (json) =>
          firstCheckIn(json)['habitId'] = 1,
      'two live check-ins for one (habit, date)': (json) {
        final checkIns = _list(json, 'checkIns');
        final copy = Map<String, Object?>.of(
          checkIns.first! as Map<String, Object?>,
        )..['id'] = 'another-id';
        checkIns.add(copy);
      },
    };
    for (final MapEntry(key: name, value: mutate) in cases.entries) {
      test('$name → corrupt', () {
        expect(parseJson(sampleJson()..let(mutate)), corrupt);
      });
    }

    test('a live and a deleted check-in for one (habit, date) are fine', () {
      // The sample already holds `check-1-old`, a tombstone for habit-1 on
      // 2026-10-01 next to the live `check-1-1`.
      expect(
        BackupCodec.parse(BackupCodec.encode(sampleBackupDocument())),
        isA<BackupParsed>(),
      );
    });

    test('a name with surrounding spaces is normalized', () {
      final json = sampleJson();
      firstHabit(json)['name'] = '  Ler  ';
      final result = parseJson(json) as BackupParsed;

      expect(result.document.habits.first.name, 'Ler');
    });

    test('a nullable field may be missing', () {
      final json = sampleJson();
      firstHabit(json)
        ..remove('deletedAt')
        ..remove('archivedAt')
        ..remove('reminderTime');
      firstCheckIn(json).remove('deletedAt');
      final result = parseJson(json) as BackupParsed;

      expect(result.document.habits.first.deletedAt, isNull);
      expect(result.document.habits.first.reminderTime, isNull);
      expect(result.document.checkIns.first.deletedAt, isNull);
    });

    test('an instant with an offset is read as the same UTC instant', () {
      final json = sampleJson();
      firstHabit(json)['createdAt'] = '2026-10-01T08:00:00.000-03:00';
      final result = parseJson(json) as BackupParsed;

      expect(result.document.habits.first.createdAt, backupFixtureTime);
      expect(result.document.habits.first.createdAt.isUtc, isTrue);
    });
  });

  group('danglingCheckIns', () {
    final document = BackupDocument(
      exportedAt: sampleExportedAt,
      habits: [backupHabit(id: 'in-file')],
      checkIns: [
        backupCheckIn(
          id: 'c-file',
          habitId: 'in-file',
          date: LocalDate(2026, 10, 1),
        ),
        backupCheckIn(
          id: 'c-local',
          habitId: 'local-only',
          date: LocalDate(2026, 10, 1),
        ),
        backupCheckIn(
          id: 'c-local-deleted',
          habitId: 'deleted-locally',
          date: LocalDate(2026, 10, 1),
        ),
        backupCheckIn(
          id: 'c-nowhere',
          habitId: 'nowhere',
          date: LocalDate(2026, 10, 1),
        ),
        backupCheckIn(
          id: 'c-nowhere-deleted',
          habitId: 'nowhere',
          date: LocalDate(2026, 10, 2),
          deletedAt: DateTime.utc(2026, 10, 3),
        ),
      ],
    );

    test('returns only check-ins whose habit is in neither set', () {
      final dangling = danglingCheckIns(document, {
        'local-only',
        // A soft-deleted local habit's id is still in the set.
        'deleted-locally',
      });

      expect(dangling.map((c) => c.id), ['c-nowhere', 'c-nowhere-deleted']);
    });

    test('is empty when every habit is known', () {
      expect(
        danglingCheckIns(document, {
          'local-only',
          'deleted-locally',
          'nowhere',
        }),
        isEmpty,
      );
    });

    test('the sample has none on an empty database', () {
      expect(danglingCheckIns(sampleBackupDocument(), {}), isEmpty);
    });
  });
}

extension<T> on T {
  /// Applies [action] to this value, for use in cascades.
  void let(void Function(T) action) => action(this);
}
