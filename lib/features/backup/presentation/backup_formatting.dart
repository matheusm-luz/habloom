import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';

/// The local date of [instant] in the medium format of the app's language:
/// "3 de nov. de 2026" / "Nov 3, 2026".
String backupDate(AppLocalizations l10n, DateTime instant) =>
    DateFormat.yMMMd(l10n.localeName).format(instant.toLocal());
