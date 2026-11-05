import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habloom/app/theme/app_spacing.dart';
import 'package:habloom/app/theme/habloom_colors.dart';
import 'package:habloom/features/habits/application/habit_actions.dart';
import 'package:habloom/features/habits/application/habit_editor_controller.dart';
import 'package:habloom/features/habits/domain/habit_name.dart';
import 'package:habloom/features/habits/presentation/habit_form_first_run.dart';
import 'package:habloom/features/habits/presentation/widgets/frequency_picker.dart';
import 'package:habloom/features/habits/presentation/widgets/habit_icon_picker.dart';
import 'package:habloom/features/habits/presentation/widgets/reminder_field.dart';
import 'package:habloom/features/reminders/application/notification_access_controller.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:habloom/l10n/gen/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// What the habit form did, returned when it closes (`null` otherwise).
enum HabitFormResult {
  /// The habit was archived. The opener shows the "Hábito arquivado" notice.
  archived,

  /// The habit was deleted. An opener showing that habit leaves too.
  deleted,
}

/// New habit (`habitId == null`) or Edit habit. Shown over the bottom bar.
///
/// Closing with unsaved changes (close button or system back) asks before
/// discarding them. Save, archive, restore and delete close the form.
///
/// With [firstRun] it is the onboarding's First habit step instead: its own
/// title and header, "Pular por agora" in place of the close button, and
/// callbacks in place of closing.
class HabitFormScreen extends ConsumerWidget {
  const new({this.habitId, this.firstRun, super.key})
    : assert(
        firstRun == null || habitId == null,
        'first-run mode creates a habit',
      );

  final String? habitId;
  final HabitFormFirstRun? firstRun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitEditorControllerProvider(habitId));
    // A local read: show nothing (not a spinner) until the draft is ready.
    if (!state.hasValue) return const Scaffold(body: SizedBox.shrink());
    return _HabitForm(habitId: habitId, firstRun: firstRun);
  }
}

class _HabitForm extends ConsumerStatefulWidget {
  const new({required this.habitId, required this.firstRun});

  final String? habitId;
  final HabitFormFirstRun? firstRun;

  @override
  ConsumerState<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<_HabitForm> {
  /// The name typed when the counter appears.
  static const int _counterFrom = 50;

  late final TextEditingController _name;
  bool _busy = false;

  HabitEditorControllerProvider get _provider =>
      habitEditorControllerProvider(widget.habitId);

  HabitEditorController get _controller => ref.read(_provider.notifier);

  HabitActions get _actions => ref.read(habitActionsProvider.notifier);

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: ref.read(_provider).requireValue.draft.name,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  HabitFormFirstRun? get _firstRun => widget.firstRun;

  /// Closes the form without asking (its changes were saved or are moot).
  /// In first-run mode, hands over to the onboarding instead.
  void _close([HabitFormResult? result]) {
    if (_firstRun case final firstRun?) {
      firstRun.onBack();
    } else {
      Navigator.of(context).pop(result);
    }
  }

  /// Runs [action] once at a time, then closes the form with [result].
  Future<void> _runAndClose(
    Future<void> Function() action, {
    HabitFormResult? result,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) _close(result);
  }

  Future<void> _save() async {
    final firstRun = _firstRun;
    if (firstRun == null) {
      await _runAndClose(_controller.save);
      return;
    }
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _controller.save();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) firstRun.onSaved();
  }

  NotificationAccessController get _access =>
      ref.read(notificationAccessControllerProvider.notifier);

  /// Turning the reminder on asks for the notification permission when it is
  /// not granted (AC14). The reminder is kept whatever the answer.
  Future<void> _setReminderOn(bool on) async {
    _controller.setReminderOn(on);
    if (!on) return;
    final access = await ref.read(notificationAccessControllerProvider.future);
    if (access != NotificationAccess.granted && mounted) {
      await _request();
    }
  }

  /// Asks for the permission, telling the onboarding first (spec 008).
  Future<void> _request() {
    _firstRun?.onPermissionRequested();
    return _access.request();
  }

  /// Archives and closes; Today shows the notice with "Desfazer".
  Future<void> _archive() => _runAndClose(
    () => _actions.archive(widget.habitId!),
    result: HabitFormResult.archived,
  );

  Future<void> _restore() =>
      _runAndClose(() => _actions.restore(widget.habitId!));

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.habitDeleteTitle),
        content: Text(l10n.habitDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: context.habloomColors.flameDeep,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.habitDeleteConfirm),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && mounted) {
      await _runAndClose(
        () => _actions.delete(widget.habitId!),
        result: HabitFormResult.deleted,
      );
    }
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.habitDiscardTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.habitDiscardConfirm),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.habloomColors;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(_provider).requireValue;
    final access = ref.watch(notificationAccessControllerProvider).value;
    final controller = _controller;
    final labelStyle = textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );

    final firstRun = _firstRun;

    return PopScope(
      // First-run mode never pops: back returns to the previous step.
      canPop: firstRun == null && !state.isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (state.isDirty) {
          unawaited(_confirmDiscard());
        } else {
          _close();
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              if (firstRun != null) ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget,
                  ),
                  child: Row(
                    children: [
                      firstRun.header,
                      const SizedBox(width: AppSpacing.md),
                      // Wraps instead of overflowing at large font sizes.
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: _busy ? null : firstRun.onSkip,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(
                                AppSizes.minTouchTarget,
                                AppSizes.minTouchTarget,
                              ),
                            ),
                            child: Text(
                              l10n.onboardingFirstHabitSkip,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.onboardingFirstHabitTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ] else
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: () => Navigator.maybePop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surface,
                        side: BorderSide(color: colors.outline),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                      ),
                      icon: Icon(
                        LucideIcons.x,
                        semanticLabel: l10n.habitFormClose,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          state.isNew
                              ? l10n.habitFormNewTitle
                              : l10n.habitFormEditTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.xl),
              ExcludeSemantics(
                child: Text(l10n.habitFormNameLabel, style: labelStyle),
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                label: l10n.habitFormNameLabel,
                child: TextField(
                  controller: _name,
                  maxLength: HabitName.maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: controller.setName,
                  buildCounter:
                      (
                        context, {
                        required currentLength,
                        required isFocused,
                        required maxLength,
                      }) => currentLength >= _counterFrom
                      ? Text(
                          l10n.habitFormNameCounter(currentLength, maxLength!),
                        )
                      : null,
                  decoration: InputDecoration(
                    hintText: l10n.habitFormNameHint,
                    helperText: l10n.habitFormNameHelper,
                    errorText: state.showNameError
                        ? l10n.habitFormNameError
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.habitFormIconLabel, style: labelStyle),
              const SizedBox(height: AppSpacing.sm),
              HabitIconPicker(
                selected: state.draft.icon,
                onSelected: controller.selectIcon,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.habitFormFrequencyLabel, style: labelStyle),
              const SizedBox(height: AppSpacing.sm),
              FrequencyPicker(
                mode: state.draft.mode,
                weekdays: state.draft.weekdays,
                showError: state.showWeekdaysError,
                onDaily: controller.setDaily,
                onSpecific: controller.setSpecific,
                onToggleWeekday: controller.toggleWeekday,
              ),
              const SizedBox(height: AppSpacing.xl),
              ReminderField(
                on: state.draft.reminderOn,
                time: state.draft.reminderTime,
                access: access,
                onChanged: (on) => unawaited(_setReminderOn(on)),
                onTimeChanged: controller.setReminderTime,
                onRequest: () => unawaited(_request()),
                onOpenSettings: () => unawaited(_access.openSettings()),
              ),
              const SizedBox(height: AppSpacing.xl),
              _StreakInfoCard(text: l10n.habitFormStreakInfo),
              if (!state.isNew) ...[
                const SizedBox(height: AppSpacing.xl),
                if (state.isArchived)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _restore,
                    icon: const Icon(LucideIcons.archiveRestore),
                    label: Text(l10n.habitFormRestore),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _archive,
                    icon: const Icon(LucideIcons.archive),
                    label: Text(l10n.habitFormArchive),
                  ),
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  onPressed: _busy ? null : _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.flameDeep,
                  ),
                  icon: const Icon(LucideIcons.trash2),
                  label: Text(l10n.habitFormDelete),
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(top: BorderSide(color: colors.outline)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: FilledButton(
                onPressed: state.canSave && !_busy ? _save : null,
                child: Text(
                  state.isNew ? l10n.habitFormCreate : l10n.habitFormSave,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The shield card at the end of the form.
class _StreakInfoCard extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.habloomColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.shield, color: colors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
