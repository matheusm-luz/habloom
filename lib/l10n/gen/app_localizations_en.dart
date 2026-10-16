// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Habloom';

  @override
  String get navToday => 'Today';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navMetrics => 'Metrics';

  @override
  String get placeholderComingSoon => 'Coming soon.';
}
