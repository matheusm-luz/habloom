import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/features/checkins/data/check_in_mapper.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';

void main() {
  final created = DateTime.utc(2026, 10, 15, 12);
  final updated = DateTime.utc(2026, 10, 15, 13);
  final completed = DateTime.utc(2026, 10, 15, 13, 30);

  test('reads a row into a CheckIn', () {
    final row = CheckInRow(
      id: 'c1',
      createdAt: created,
      updatedAt: updated,
      habitId: 'h1',
      date: LocalDate(2026, 10, 15),
      completedAt: completed,
    );
    final checkIn = CheckInMapper.fromRow(row);
    expect(
      checkIn,
      CheckIn(
        id: 'c1',
        habitId: 'h1',
        date: LocalDate(2026, 10, 15),
        completedAt: completed,
        createdAt: created,
        updatedAt: updated,
      ),
    );
    expect(checkIn.completedAt.isUtc, isTrue);
    expect(checkIn.createdAt.isUtc, isTrue);
  });
}
