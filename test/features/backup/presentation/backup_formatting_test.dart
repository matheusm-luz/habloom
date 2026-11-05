import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/backup/presentation/backup_formatting.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final pt = lookupAppLocalizations(const Locale('pt'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('a local instant gives its date in the medium format', () {
    final instant = DateTime(2026, 11, 3, 9);

    expect(backupDate(pt, instant), '3 de nov. de 2026');
    expect(backupDate(en, instant), 'Nov 3, 2026');
  });

  test('a UTC instant is shown on its local date', () {
    // 02:30 UTC on Nov 4 is still Nov 3 in UTC−3 (Brazil).
    final instant = DateTime.utc(2026, 11, 4, 2, 30);
    final local = instant.toLocal();

    expect(backupDate(pt, instant), DateFormat.yMMMd('pt').format(local));
    expect(backupDate(en, instant), DateFormat.yMMMd('en').format(local));
    if (local.timeZoneOffset == const Duration(hours: -3)) {
      expect(backupDate(pt, instant), '3 de nov. de 2026');
    }
  });
}
