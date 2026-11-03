import 'dart:ui';

import 'package:habloom/app/locale_resolution.dart';
import 'package:habloom/features/reminders/domain/planned_reminder.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The localised texts of reminder notifications, read without a
/// `BuildContext` (the scheduler and the background isolate have none).
///
/// The `locale` defaults to the device locale and is resolved as the app does,
/// so an English device gets en-US and any other language pt-BR.
final class NotificationCopy {
  new({Locale? locale})
    : _l10n = lookupAppLocalizations(
        resolveAppLocale(locale ?? PlatformDispatcher.instance.locale),
      );

  final AppLocalizations _l10n;

  String title(PlannedReminder reminder) => reminder.title;

  String body(PlannedReminder reminder) => switch (reminder.body) {
    ReminderBody.normal => _l10n.reminderNotificationBody,
    ReminderBody.atRisk => _l10n.reminderNotificationBodyAtRisk,
  };

  String get markDoneAction => _l10n.reminderNotificationMarkDone;

  String get channelName => _l10n.reminderChannelName;

  String get channelDescription => _l10n.reminderChannelDescription;
}
