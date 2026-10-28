import 'package:flutter/material.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/core/widgets/flower_icon.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The provisional Habloom logo: a small flower and the "Habloom" wordmark.
/// Screen readers announce it once, as the app name.
class HabloomLogo extends StatelessWidget {
  const new({super.key});

  static const double _flowerSize = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    final name = AppLocalizations.of(context).appTitle;
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FlowerIcon(size: _flowerSize),
          const SizedBox(width: AppSpacing.sm),
          Text(
            name,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
