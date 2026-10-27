import 'package:drift/drift.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/data/check_in_mapper.dart';
import 'package:habloom/features/checkins/data/check_ins_dao.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';
import 'package:habloom/features/checkins/domain/check_in_repository.dart';

/// [CheckInRepository] on the Drift `check_ins` table.
///
/// Every write sets `updated_at` to the clock's current instant, in UTC.
final class DriftCheckInRepository implements CheckInRepository {
  new(this._dao, this._clock, this._ids);

  final CheckInsDao _dao;
  final Clock _clock;
  final IdGenerator _ids;

  DateTime _now() => _clock.now().toUtc();

  @override
  Stream<List<CheckIn>> watchAll() => _dao.watchLive().map(
    (rows) => List.unmodifiable(rows.map(CheckInMapper.fromRow)),
  );

  @override
  Future<bool> toggle(String habitId, LocalDate date) =>
      _dao.transaction(() async {
        final now = _now();
        final live = await _dao.findLive(habitId, date);
        if (live != null) {
          await _dao.updateRow(
            live.id,
            CheckInsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
          return false;
        }

        final deleted = await _dao.findLatestDeleted(habitId, date);
        if (deleted != null) {
          await _dao.updateRow(
            deleted.id,
            CheckInsCompanion(
              deletedAt: const Value(null),
              completedAt: Value(now),
              updatedAt: Value(now),
            ),
          );
          return true;
        }

        await _dao.insertRow(
          CheckInsCompanion.insert(
            id: _ids.newId(),
            createdAt: now,
            updatedAt: now,
            habitId: habitId,
            date: date,
            completedAt: now,
          ),
        );
        return true;
      });
}
