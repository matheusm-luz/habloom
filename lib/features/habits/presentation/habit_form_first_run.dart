import 'package:flutter/widgets.dart';

/// Turns the New habit form into the onboarding's First habit step
/// (spec 008). Plain callbacks, so `habits` never depends on `onboarding`.
@immutable
class HabitFormFirstRun {
  const new({
    required this.header,
    required this.onSaved,
    required this.onSkip,
    required this.onBack,
    required this.onPermissionRequested,
  });

  /// Shown above the title: the onboarding step dots.
  final Widget header;

  /// The habit was created; the form does not pop.
  final VoidCallback onSaved;

  /// "Pular por agora": leave without creating a habit.
  final VoidCallback onSkip;

  /// System back on a clean form, or after confirming the discard dialog.
  final VoidCallback onBack;

  /// Called right before the form asks for the notification permission.
  final VoidCallback onPermissionRequested;
}
