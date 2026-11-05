import 'dart:convert';

import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/local_time.dart';
import 'package:habloom/features/backup/domain/backup_document.dart';
import 'package:habloom/features/backup/domain/backup_parse_result.dart';
import 'package:habloom/features/backup/domain/backup_records.dart';
import 'package:habloom/features/habits/domain/habit_name.dart';
import 'package:habloom/features/habits/domain/schedule.dart';

/// Writes and reads the backup file format, version 1 (see
/// docs/architecture/data-model.md, "Export format").
///
/// Every field is validated by hand so that each failure maps to one
/// [BackupParseError]. Instants are ISO-8601 UTC with milliseconds; dates are
/// `yyyy-MM-dd`; reminder times `HH:mm`.
abstract final class BackupCodec {
  static const JsonEncoder _encoder = JsonEncoder.withIndent('  ');

  /// The schedule types the `scheduleType` column may hold.
  static const String dailyType = 'daily';
  static const String weekdaysType = 'weekdays';

  /// [document] as indented JSON text.
  static String encode(BackupDocument document) => _encoder.convert({
    'format': BackupDocument.formatId,
    'version': BackupDocument.currentVersion,
    'exportedAt': _writeInstant(document.exportedAt),
    'habits': [for (final habit in document.habits) _writeHabit(habit)],
    'checkIns': [
      for (final checkIn in document.checkIns) _writeCheckIn(checkIn),
    ],
    'settings': const <String, Object?>{},
  });

  /// Reads [source] as a backup file. Nothing is written anywhere; the
  /// caller decides what to do with the result.
  static BackupParseResult parse(String source) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      return const BackupRejected(BackupParseError.notABackup);
    }
    if (json is! Map<String, Object?> ||
        json['format'] != BackupDocument.formatId) {
      return const BackupRejected(BackupParseError.notABackup);
    }
    final version = json['version'];
    if (version is! int || version < 1) {
      return const BackupRejected(BackupParseError.corrupt);
    }
    if (version > BackupDocument.currentVersion) {
      return const BackupRejected(BackupParseError.newerVersion);
    }
    try {
      final document = BackupDocument(
        exportedAt: _readInstant(json['exportedAt']),
        habits: [for (final row in _readList(json['habits'])) _readHabit(row)],
        checkIns: [
          for (final row in _readList(json['checkIns'])) _readCheckIn(row),
        ],
      );
      _checkInvariants(document);
      return BackupParsed(document);
    } on _CorruptRecord {
      return const BackupRejected(BackupParseError.corrupt);
    }
  }

  // Writing.

  static Map<String, Object?> _writeHabit(BackupHabit habit) => {
    'id': habit.id,
    'createdAt': _writeInstant(habit.createdAt),
    'updatedAt': _writeInstant(habit.updatedAt),
    'deletedAt': _writeOptionalInstant(habit.deletedAt),
    'name': habit.name,
    'iconKey': habit.iconKey,
    'scheduleType': habit.scheduleType,
    'weekdaysMask': habit.weekdaysMask,
    'startDate': habit.startDate.toIsoString(),
    'sortOrder': habit.sortOrder,
    'archivedAt': _writeOptionalInstant(habit.archivedAt),
    'reminderTime': habit.reminderTime?.toIsoString(),
  };

  static Map<String, Object?> _writeCheckIn(BackupCheckIn checkIn) => {
    'id': checkIn.id,
    'createdAt': _writeInstant(checkIn.createdAt),
    'updatedAt': _writeInstant(checkIn.updatedAt),
    'deletedAt': _writeOptionalInstant(checkIn.deletedAt),
    'habitId': checkIn.habitId,
    'date': checkIn.date.toIsoString(),
    'completedAt': _writeInstant(checkIn.completedAt),
  };

  /// UTC with exactly three fraction digits (the database precision).
  static String _writeInstant(DateTime instant) =>
      _toMillis(instant).toIso8601String();

  static String? _writeOptionalInstant(DateTime? instant) =>
      instant == null ? null : _writeInstant(instant);

  static DateTime _toMillis(DateTime instant) =>
      DateTime.fromMillisecondsSinceEpoch(
        instant.millisecondsSinceEpoch,
        isUtc: true,
      );

  // Reading. Every helper throws [_CorruptRecord] on invalid input.

  static List<Map<String, Object?>> _readList(Object? value) {
    if (value is! List<Object?>) throw const _CorruptRecord();
    return [
      for (final row in value)
        if (row is Map<String, Object?>) row else throw const _CorruptRecord(),
    ];
  }

  static BackupHabit _readHabit(Map<String, Object?> row) {
    final scheduleType = _readString(row['scheduleType']);
    final weekdaysMask = _readInt(row['weekdaysMask']);
    final isDaily = weekdaysMask == Schedule.dailyMask;
    final validSchedule =
        weekdaysMask >= 1 &&
        weekdaysMask <= Schedule.dailyMask &&
        switch (scheduleType) {
          dailyType => isDaily,
          weekdaysType => !isDaily,
          _ => false,
        };
    if (!validSchedule) throw const _CorruptRecord();

    final rawName = _readString(row['name']);
    if (!HabitName.isValid(rawName)) throw const _CorruptRecord();

    final sortOrder = _readInt(row['sortOrder']);
    if (sortOrder < 0) throw const _CorruptRecord();

    return BackupHabit(
      id: _readId(row['id']),
      createdAt: _readInstant(row['createdAt']),
      updatedAt: _readInstant(row['updatedAt']),
      deletedAt: _readOptionalInstant(row['deletedAt']),
      name: HabitName.normalize(rawName),
      iconKey: _readNonEmpty(row['iconKey']),
      scheduleType: scheduleType,
      weekdaysMask: weekdaysMask,
      startDate: _readDate(row['startDate']),
      sortOrder: sortOrder,
      archivedAt: _readOptionalInstant(row['archivedAt']),
      reminderTime: _readOptionalTime(row['reminderTime']),
    );
  }

  static BackupCheckIn _readCheckIn(Map<String, Object?> row) => BackupCheckIn(
    id: _readId(row['id']),
    createdAt: _readInstant(row['createdAt']),
    updatedAt: _readInstant(row['updatedAt']),
    deletedAt: _readOptionalInstant(row['deletedAt']),
    habitId: _readId(row['habitId']),
    date: _readDate(row['date']),
    completedAt: _readInstant(row['completedAt']),
  );

  /// Duplicate ids, or two live check-ins for one (habit, date): a real
  /// export cannot contain them.
  static void _checkInvariants(BackupDocument document) {
    final habitIds = <String>{};
    for (final habit in document.habits) {
      if (!habitIds.add(habit.id)) throw const _CorruptRecord();
    }
    final checkInIds = <String>{};
    final liveDays = <(String, LocalDate)>{};
    for (final checkIn in document.checkIns) {
      if (!checkInIds.add(checkIn.id)) throw const _CorruptRecord();
      if (!checkIn.isDeleted &&
          !liveDays.add((checkIn.habitId, checkIn.date))) {
        throw const _CorruptRecord();
      }
    }
  }

  static String _readString(Object? value) =>
      value is String ? value : throw const _CorruptRecord();

  static String _readNonEmpty(Object? value) {
    final text = _readString(value);
    if (text.isEmpty) throw const _CorruptRecord();
    return text;
  }

  static String _readId(Object? value) => _readNonEmpty(value);

  static int _readInt(Object? value) =>
      value is int ? value : throw const _CorruptRecord();

  static LocalDate _readDate(Object? value) =>
      LocalDate.tryParse(_readString(value)) ?? (throw const _CorruptRecord());

  static LocalTime? _readOptionalTime(Object? value) => value == null
      ? null
      : LocalTime.tryParse(_readString(value)) ??
            (throw const _CorruptRecord());

  /// `yyyy-MM-ddTHH:mm:ss[.f{1,6}]` followed by `Z` or `±HH:mm`.
  static final RegExp _instantPattern = RegExp(
    r'^(\d{4}-\d{2}-\d{2})T(\d{2}):(\d{2}):(\d{2})(\.\d{1,6})?'
    r'(Z|[+-]\d{2}:\d{2})$',
  );

  static DateTime _readInstant(Object? value) {
    final match = _instantPattern.firstMatch(_readString(value));
    if (match == null ||
        LocalDate.tryParse(match.group(1)!) == null ||
        int.parse(match.group(2)!) > 23 ||
        int.parse(match.group(3)!) > 59 ||
        int.parse(match.group(4)!) > 59) {
      throw const _CorruptRecord();
    }
    // Stored precision is milliseconds; finer digits are dropped.
    return _toMillis(DateTime.parse(match.group(0)!));
  }

  static DateTime? _readOptionalInstant(Object? value) =>
      value == null ? null : _readInstant(value);
}

/// The check-ins of [document] whose habit is neither in the file nor among
/// [localHabitIds] (every local habit id, soft-deleted ones included).
/// Importing them would break the `check_ins.habit_id` foreign key, so a
/// non-empty result means the file is corrupt. Tombstones count too.
List<BackupCheckIn> danglingCheckIns(
  BackupDocument document,
  Set<String> localHabitIds,
) {
  final fileHabitIds = {for (final habit in document.habits) habit.id};
  return [
    for (final checkIn in document.checkIns)
      if (!fileHabitIds.contains(checkIn.habitId) &&
          !localHabitIds.contains(checkIn.habitId))
        checkIn,
  ];
}

/// Thrown inside [BackupCodec.parse] when a field is invalid.
final class _CorruptRecord implements Exception {
  const new();
}
