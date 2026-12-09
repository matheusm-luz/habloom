import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habloom/app/router.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/time/clock.dart';
import 'package:habloom/core/time/clock_provider.dart';
import 'package:habloom/core/time/local_date.dart';
import 'package:habloom/core/time/today_provider.dart';
import 'package:habloom/core/widgets/habloom_logo.dart';
import 'package:habloom/features/habits/application/habits_providers.dart';
import 'package:habloom/features/habits/domain/day_part.dart';
import 'package:habloom/features/habits/presentation/habit_icon_visuals.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Today's header: logo, long date and greeting, with the "Backup e
/// dados" button at the top end. The date and greeting follow the clock
/// (midnight and the greeting boundaries) while open.
class TodayHeader extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clock = ref.watch(clockProvider);
    // Before the streams' first value, read the clock so the first frame is
    // never blank.
    final today = ref.watch(todayProvider).value ?? clock.today();
    final dayPart =
        ref.watch(dayPartProvider).value ?? DayPart.at(clock.now().toLocal());

    // The button sits beside the whole header, so the header keeps its
    // height (the logo row is shorter than a 48 dp target).
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _texts(context, l10n, today, dayPart)),
        IconButton(
          tooltip: l10n.todaySettingsButton,
          color: context.habloomColors.textSecondary,
          onPressed: () => unawaited(context.push(AppRoutes.settings)),
          icon: Icon(
            LucideIcons.settings,
            semanticLabel: l10n.todaySettingsButton,
          ),
        ),
      ],
    );
  }

  Widget _texts(
    BuildContext context,
    AppLocalizations l10n,
    LocalDate today,
    DayPart dayPart,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HabloomLogo(),
        const SizedBox(height: AppSpacing.md),
        Text(
          _longDate(l10n, today),
          style: textTheme.bodyMedium?.copyWith(
            color: context.habloomColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            switch (dayPart) {
              DayPart.morning => l10n.todayGreetingMorning,
              DayPart.afternoon => l10n.todayGreetingAfternoon,
              DayPart.evening => l10n.todayGreetingEvening,
            },
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  /// "Quinta, 15 de outubro" / "Thursday, October 15".
  static String _longDate(AppLocalizations l10n, LocalDate date) =>
      l10n.todayHeaderDate(
        weekdayLongName(l10n, date.weekday),
        date.day,
        DateFormat.MMMM(l10n.localeName)
            .format(DateTime(date.year, date.month)),
      );
}
