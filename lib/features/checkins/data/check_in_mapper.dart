import 'package:habloom/core/db/app_database.dart';
import 'package:habloom/features/checkins/domain/check_in.dart';

/// Converts `check_ins` rows to [CheckIn].
abstract final class CheckInMapper {
  /// The domain check-in of [row].
  static CheckIn fromRow(CheckInRow row) => CheckIn(
    id: row.id,
    habitId: row.habitId,
    date: row.date,
    completedAt: row.completedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
