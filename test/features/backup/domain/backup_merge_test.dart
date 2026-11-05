import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_merge.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';

import '../../../helpers/backup_fixtures.dart';

final now = DateTime.utc(2026, 11, 3, 12);
final t0 = DateTime.utc(2026, 10, 1, 11);
final t1 = DateTime.utc(2026, 10, 5, 11);
final t2 = DateTime.utc(2026, 10, 9, 11);

BackupDocument doc({
  List<BackupHabit> habits = const [],
  List<BackupCheckIn> checkIns = const [],
}) => BackupDocument(exportedAt: now, habits: habits, checkIns: checkIns);

BackupSnapshot snap({
  List<BackupHabit> habits = const [],
  List<BackupCheckIn> checkIns = const [],
}) => BackupSnapshot(habits: habits, checkIns: checkIns);

/// Applies [plan] to [local] the way the store writes it: by id.
BackupSnapshot apply(BackupSnapshot local, BackupMergePlan plan) {
  final habits = {for (final h in local.habits) h.id: h};
  for (final h in plan.habitWrites) {
    habits[h.id] = h;
  }
  final checkIns = {for (final c in local.checkIns) c.id: c};
  for (final c in plan.checkInWrites) {
    checkIns[c.id] = c;
  }
  return BackupSnapshot(
    habits: habits.values.toList(),
    checkIns: checkIns.values.toList(),
  );
}

BackupHabit habit(
  String id, {
  DateTime? updatedAt,
  DateTime? deletedAt,
  int sortOrder = 0,
  String name = 'Ler',
  DateTime? createdAt,
}) => backupHabit(
  id: id,
  name: name,
  sortOrder: sortOrder,
  createdAt: createdAt ?? t0,
  updatedAt: updatedAt ?? t0,
  deletedAt: deletedAt,
);

BackupCheckIn checkIn(
  String id, {
  String habitId = 'h',
  LocalDate? date,
  DateTime? updatedAt,
  DateTime? deletedAt,
}) => backupCheckIn(
  id: id,
  habitId: habitId,
  date: date ?? LocalDate(2026, 10, 14),
  createdAt: t0,
  updatedAt: updatedAt ?? t0,
  deletedAt: deletedAt,
);

void main() {
  group('last write wins', () {
    // One case per rule, for habits; check-ins below mirror it.
    final habitCases =
        <
          String,
          ({
            List<BackupHabit> local,
            BackupHabit incoming,
            BackupHabit? written,
            int changed,
          })
        >{
          'unknown id → insert': (
            local: [],
            incoming: habit('h', name: 'Novo'),
            written: habit('h', name: 'Novo'),
            changed: 1,
          ),
          'file newer → replace': (
            local: [habit('h')],
            incoming: habit('h', name: 'Correr', updatedAt: t1),
            written: habit('h', name: 'Correr', updatedAt: t1),
            changed: 1,
          ),
          'file older → keep local': (
            local: [habit('h', updatedAt: t1)],
            incoming: habit('h', name: 'Correr'),
            written: null,
            changed: 0,
          ),
          'equal updatedAt → keep local': (
            local: [habit('h', updatedAt: t1)],
            incoming: habit('h', name: 'Correr', updatedAt: t1),
            written: null,
            changed: 0,
          ),
          'newer tombstone → soft delete': (
            local: [habit('h')],
            incoming: habit('h', updatedAt: t1, deletedAt: t1),
            written: habit('h', updatedAt: t1, deletedAt: t1),
            changed: 1,
          ),
          'newer live row over a local tombstone → restore': (
            local: [habit('h', updatedAt: t1, deletedAt: t1)],
            incoming: habit('h', updatedAt: t2),
            written: habit('h', updatedAt: t2),
            changed: 1,
          ),
          'older tombstone → local live row kept': (
            local: [habit('h', updatedAt: t2)],
            incoming: habit('h', updatedAt: t1, deletedAt: t1),
            written: null,
            changed: 0,
          ),
        };
    for (final MapEntry(key: name, value: c) in habitCases.entries) {
      test('habit: $name', () {
        final local = snap(habits: c.local);
        final plan = planMerge(
          local: local,
          incoming: doc(habits: [c.incoming]),
          now: now,
        );

        expect(plan.habitWrites, [?c.written]);
        expect(plan.habitsChanged, c.changed);
        expect(plan.checkInWrites, isEmpty);
        expect(plan.isEmpty, c.written == null);
        final merged = apply(local, plan).habits.map((h) => h.id);
        for (final h in c.local) {
          expect(merged, contains(h.id));
        }
      });
    }

    final checkInCases =
        <
          String,
          ({
            List<BackupCheckIn> local,
            BackupCheckIn incoming,
            BackupCheckIn? written,
            int changed,
          })
        >{
          'unknown id → insert': (
            local: [],
            incoming: checkIn('c'),
            written: checkIn('c'),
            changed: 1,
          ),
          'file newer → replace': (
            local: [checkIn('c')],
            incoming: checkIn(
              'c',
              date: LocalDate(2026, 10, 15),
              updatedAt: t1,
            ),
            written: checkIn('c', date: LocalDate(2026, 10, 15), updatedAt: t1),
            changed: 1,
          ),
          'file older → keep local': (
            local: [checkIn('c', updatedAt: t1)],
            incoming: checkIn('c', deletedAt: t0),
            written: null,
            changed: 0,
          ),
          'equal updatedAt → keep local': (
            local: [checkIn('c', updatedAt: t1)],
            incoming: checkIn('c', updatedAt: t1, deletedAt: t1),
            written: null,
            changed: 0,
          ),
          'newer tombstone → soft delete': (
            local: [checkIn('c')],
            incoming: checkIn('c', updatedAt: t1, deletedAt: t1),
            written: checkIn('c', updatedAt: t1, deletedAt: t1),
            changed: 1,
          ),
          'newer live row over a local tombstone → restore': (
            local: [checkIn('c', updatedAt: t1, deletedAt: t1)],
            incoming: checkIn('c', updatedAt: t2),
            written: checkIn('c', updatedAt: t2),
            changed: 1,
          ),
        };
    for (final MapEntry(key: name, value: c) in checkInCases.entries) {
      test('check-in: $name', () {
        final local = snap(habits: [habit('h')], checkIns: c.local);
        final plan = planMerge(
          local: local,
          incoming: doc(habits: [habit('h')], checkIns: [c.incoming]),
          now: now,
        );

        expect(plan.checkInWrites, [?c.written]);
        expect(plan.checkInsChanged, c.changed);
        expect(plan.habitWrites, isEmpty);
        final merged = apply(local, plan).checkIns.map((x) => x.id);
        for (final x in c.local) {
          expect(merged, contains(x.id));
        }
      });
    }

    test('a local row absent from the file is untouched', () {
      final local = snap(
        habits: [habit('a'), habit('b', sortOrder: 1)],
        checkIns: [checkIn('c', habitId: 'a')],
      );
      final plan = planMerge(local: local, incoming: doc(), now: now);

      expect(plan.isEmpty, isTrue);
      expect(plan.habitsChanged, 0);
      expect(plan.checkInsChanged, 0);
    });
  });

  group('live check-in collisions', () {
    final day = LocalDate(2026, 10, 14);
    final h = habit('h');

    test('the newer file row stays live; the local one is soft-deleted', () {
      final plan = planMerge(
        local: snap(habits: [h], checkIns: [checkIn('local')]),
        incoming: doc(
          habits: [h],
          checkIns: [checkIn('file', updatedAt: t1)],
        ),
        now: now,
      );

      expect(plan.checkInWrites, [
        checkIn('local').copyWith(deletedAt: now, updatedAt: now),
        checkIn('file', updatedAt: t1),
      ]);
      // The inserted file row plus the local loser.
      expect(plan.checkInsChanged, 2);
    });

    test('the newer local row stays live; the file row lands deleted', () {
      final plan = planMerge(
        local: snap(
          habits: [h],
          checkIns: [checkIn('local', updatedAt: t1)],
        ),
        incoming: doc(habits: [h], checkIns: [checkIn('file')]),
        now: now,
      );

      expect(plan.checkInWrites, [
        checkIn('file').copyWith(deletedAt: now, updatedAt: now),
      ]);
      expect(plan.checkInsChanged, 1);
    });

    test('a tie keeps the local row live', () {
      final plan = planMerge(
        local: snap(
          habits: [h],
          checkIns: [checkIn('local', updatedAt: t1)],
        ),
        incoming: doc(
          habits: [h],
          checkIns: [checkIn('file', updatedAt: t1)],
        ),
        now: now,
      );

      expect(plan.checkInWrites, [
        checkIn('file', updatedAt: t1).copyWith(deletedAt: now, updatedAt: now),
      ]);
    });

    test('a live and a deleted row for one day do not collide', () {
      final plan = planMerge(
        local: snap(
          habits: [h],
          checkIns: [checkIn('local', updatedAt: t1)],
        ),
        incoming: doc(
          habits: [h],
          checkIns: [checkIn('file', deletedAt: t0)],
        ),
        now: now,
      );

      expect(plan.checkInWrites, [checkIn('file', deletedAt: t0)]);
    });

    test('deleted-final rows are written before live ones', () {
      final plan = planMerge(
        local: snap(
          habits: [h],
          checkIns: [checkIn('local', date: day)],
        ),
        incoming: doc(
          habits: [h],
          checkIns: [
            checkIn('live-new', date: day.plusDays(1)),
            checkIn('winner', date: day, updatedAt: t1),
            checkIn('tomb', date: day.plusDays(2), deletedAt: t0),
          ],
        ),
        now: now,
      );
      final deletedFlags = plan.checkInWrites.map((c) => c.isDeleted).toList();

      expect(deletedFlags, [true, true, false, false]);
      expect(
        plan.checkInWrites.map((c) => c.id),
        containsAll(['local', 'tomb', 'live-new', 'winner']),
      );
    });

    test('a second merge of the same file changes nothing', () {
      final local = snap(habits: [h], checkIns: [checkIn('local')]);
      final incoming = doc(
        habits: [h],
        checkIns: [checkIn('file', updatedAt: t1)],
      );
      final once = apply(
        local,
        planMerge(local: local, incoming: incoming, now: now),
      );
      final again = planMerge(
        local: once,
        incoming: incoming,
        now: now.add(const Duration(days: 1)),
      );

      expect(again.isEmpty, isTrue);
      expect(again.checkInsChanged, 0);
    });
  });

  group('habit order', () {
    test('renumbers non-deleted habits by (sortOrder, createdAt, id)', () {
      final local = snap(
        habits: [
          habit('a'),
          habit('b', sortOrder: 2),
          habit('dead', sortOrder: 1, deletedAt: t0),
        ],
      );
      final plan = planMerge(
        local: local,
        incoming: doc(
          habits: [
            // Same sortOrder as `a`, created later → after it.
            habit('c', createdAt: t1, updatedAt: t1),
            // Same sortOrder and createdAt as `a`: the id breaks the tie.
            habit('0'),
          ],
        ),
        now: now,
      );
      final merged = apply(local, plan);
      final live = merged.habits.where((h) => !h.isDeleted).toList()
        ..sort((x, y) => x.sortOrder.compareTo(y.sortOrder));

      expect(live.map((h) => h.id), ['0', 'a', 'c', 'b']);
      expect(live.map((h) => h.sortOrder), [0, 1, 2, 3]);
      // The deleted habit keeps its sortOrder.
      expect(merged.habits.firstWhere((h) => h.id == 'dead').sortOrder, 1);
      // Only the two inserted habits count.
      expect(plan.habitsChanged, 2);
    });

    test(
      'writes only habits whose sortOrder changes, with updatedAt = now',
      () {
        final local = snap(habits: [habit('a'), habit('b', sortOrder: 5)]);
        final plan = planMerge(local: local, incoming: doc(), now: now);

        expect(plan.habitWrites, [
          habit('b', sortOrder: 1).copyWith(updatedAt: now),
        ]);
        expect(plan.habitsChanged, 0);
        expect(plan.checkInsChanged, 0);
      },
    );

    test('duplicates are spread over 0..n-1', () {
      final local = snap(
        habits: [habit('a', sortOrder: 1), habit('b', sortOrder: 1)],
      );
      final plan = planMerge(local: local, incoming: doc(), now: now);
      final merged = apply(local, plan).habits;

      expect(merged.map((h) => h.sortOrder), unorderedEquals([0, 1]));
    });

    test('an inserted renumbered habit is written once, renumbered', () {
      final plan = planMerge(
        local: snap(habits: [habit('a')]),
        incoming: doc(habits: [habit('b', sortOrder: 7)]),
        now: now,
      );

      expect(plan.habitWrites, [
        habit('b', sortOrder: 1).copyWith(updatedAt: now),
      ]);
      expect(plan.habitsChanged, 1);
    });
  });

  group('idempotence', () {
    test('merging a document into its own merge result is empty', () {
      final local = snap(
        habits: [habit('h1'), habit('h2', sortOrder: 1)],
        checkIns: [checkIn('c1', habitId: 'h1')],
      );
      final incoming = sampleBackupDocument();
      final once = apply(
        local,
        planMerge(local: local, incoming: incoming, now: now),
      );
      final again = planMerge(local: once, incoming: incoming, now: now);

      expect(again.isEmpty, isTrue);
      expect(again.habitsChanged, 0);
      expect(again.checkInsChanged, 0);
    });

    test("merging a snapshot's own export is empty", () {
      final sample = sampleBackupDocument();
      final plan = planMerge(
        local: snap(habits: sample.habits, checkIns: sample.checkIns),
        incoming: sample,
        now: now,
      );

      expect(plan.isEmpty, isTrue);
    });

    test(
      'into an empty snapshot every file row is inserted, no renumbering',
      () {
        final sample = sampleBackupDocument();
        final plan = planMerge(local: snap(), incoming: sample, now: now);

        expect(plan.habitWrites, unorderedEquals(sample.habits));
        expect(plan.checkInWrites, unorderedEquals(sample.checkIns));
        expect(plan.habitsChanged, 5);
        expect(plan.checkInsChanged, 122);
      },
    );
  });

  test(
    'a collision loser stamp stays newer than a file row from the future',
    () {
      // A phone with its clock ahead wrote both rows; the file row loses.
      final future = now.add(const Duration(days: 30));
      final h = habit('h');
      final local = snap(
        habits: [h],
        checkIns: [
          checkIn('local', updatedAt: future.add(const Duration(days: 1))),
        ],
      );
      final incoming = doc(
        habits: [h],
        checkIns: [checkIn('file', updatedAt: future)],
      );
      final plan = planMerge(local: local, incoming: incoming, now: now);
      final once = apply(local, plan);

      expect(plan.checkInWrites.single.isDeleted, isTrue);
      expect(plan.checkInWrites.single.updatedAt.isAfter(future), isTrue);
      expect(
        planMerge(local: once, incoming: incoming, now: now).isEmpty,
        isTrue,
      );
    },
  );
}
