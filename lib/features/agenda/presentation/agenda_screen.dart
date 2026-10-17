import 'package:flutter/material.dart';
import 'package:habloom/core/widgets/placeholder_view.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';

/// The Agenda (garden calendar) tab. Placeholder for now.
class AgendaScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: PlaceholderView(title: AppLocalizations.of(context).navAgenda),
    ),
  );
}
