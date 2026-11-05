import 'package:habloom/core/ids/id_generator.dart';
import 'package:habloom/core/settings/app_settings_dao.dart';
import 'package:habloom/core/time/clock.dart';

/// Device-local key/value settings, stored in `app_settings`.
///
/// Values are JSON text; callers encode and decode them. Keys are namespaced
/// by feature, e.g. `backup.lastExportAt`.
final class AppSettingsStore {
  const new(this._dao, this._clock, this._ids);

  final AppSettingsDao _dao;
  final Clock _clock;
  final IdGenerator _ids;

  /// The value under [key], emitted again on every change; `null` if unset.
  Stream<String?> watch(String key) => _dao.watchValue(key);

  /// The value under [key], or `null`, read once.
  Future<String?> read(String key) => _dao.getValue(key);

  /// Stores [value] under [key], replacing any previous value.
  Future<void> write(String key, String value) => _dao.upsert(
    key: key,
    value: value,
    now: _clock.now().toUtc(),
    newId: _ids.newId,
  );
}
