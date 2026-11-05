import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:habloom/core/settings/app_settings_providers.dart';
import 'package:habloom/features/onboarding/domain/onboarding_flow.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:habloom/features/reminders/application/notification_access_controller.dart';
import 'package:habloom/features/reminders/application/reminder_providers.dart';
import 'package:habloom/features/reminders/domain/notification_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_controller.freezed.dart';
part 'onboarding_controller.g.dart';

/// What the onboarding screen shows.
@freezed
abstract class OnboardingViewState with _$OnboardingViewState {
  const factory({
    required OnboardingStep step,

    /// Whether the Notifications step is part of the flow on this device.
    required bool showNotifications,

    /// The 1-based position of [step] among the shown steps.
    required int position,

    /// The number of steps shown: 3 or 4.
    required int total,

    /// The flow ended (finished or skipped): the screen opens Today.
    required bool finished,
  }) = _OnboardingViewState;
}

/// Drives the first-run flow and remembers it in `onboarding.progress`.
///
/// Every transition is written before the state changes, so leaving the app
/// at any point resumes at the last step shown (AC11).
@Riverpod(keepAlive: true)
class OnboardingController extends _$OnboardingController {
  OnboardingStep _step = OnboardingStep.welcome;
  bool _permissionRequested = false;
  bool _runtimePermission = false;
  NotificationAccess _access = NotificationAccess.blocked;
  bool _finished = false;

  /// Set once [build] has read the stored progress.
  bool _ready = false;

  @override
  Future<OnboardingViewState> build() async {
    _ready = false;
    _finished = false;
    // Keeps the access controller alive and follows it, so the dots drop
    // from 4 to 3 as soon as the permission is granted.
    ref.listen(notificationAccessControllerProvider, (_, next) {
      if (next case AsyncData(:final value) when value != _access) {
        _access = value;
        if (_ready && !_finished) _emit();
      }
    });
    _runtimePermission = await ref
        .read(notificationAccessGatewayProvider)
        .hasRuntimePermission();
    _access = await ref.read(notificationAccessControllerProvider.future);

    final store = ref.read(appSettingsStoreProvider);
    final progress = OnboardingProgressCodec.decode(
      await store.read(OnboardingProgressCodec.settingsKey),
    );
    switch (progress) {
      case OnboardingDone():
        _step = OnboardingStep.welcome;
        _permissionRequested = false;
        _finished = true;
        _ready = true;
        return _view();
      case OnboardingNotStarted():
        _step = OnboardingStep.welcome;
        _permissionRequested = false;
        await _write(_inProgress());
      case OnboardingInProgress(:final step, :final permissionRequested):
        _step = step;
        _permissionRequested = permissionRequested;
    }
    if (_step == OnboardingStep.notifications && !_notificationsApply) {
      await _write(const OnboardingDone());
      _finished = true;
    }
    _ready = true;
    return _view();
  }

  /// Welcome → Streak and shield → First habit.
  Future<void> next() async {
    final next = OnboardingFlow.next(
      _step,
      showNotifications: _showNotifications,
    );
    if (next == null) {
      await _finish();
      return;
    }
    await _write(_inProgress(step: next));
    _step = next;
    _emit();
  }

  /// The previous step; nothing on Welcome.
  Future<void> back() async {
    final previous = OnboardingFlow.previous(_step);
    if (previous == null) return;
    await _write(_inProgress(step: previous));
    _step = previous;
    _emit();
  }

  /// "Pular": ends the flow without asking for anything.
  Future<void> skip() => _finish();

  /// The first habit was created.
  Future<void> habitSaved() => next();

  /// "Pular por agora" on the habit form.
  Future<void> skipHabit() => next();

  /// The habit form is about to ask for the notification permission: the
  /// Notifications step no longer applies, even after a resume.
  Future<void> permissionRequestedInForm() async {
    if (_permissionRequested) return;
    await _write(_inProgress(permissionRequested: true));
    _permissionRequested = true;
    _emit();
  }

  /// "Permitir notificações": shows the system dialog; whatever the answer,
  /// the flow ends.
  Future<void> allowNotifications() async {
    try {
      await ref.read(notificationAccessControllerProvider.notifier).request();
    } on Exception {
      // Denying or failing is not an error here (spec 008).
    }
    await _finish();
  }

  /// "Agora não": ends the flow without asking.
  Future<void> declineNotifications() => _finish();

  bool get _notificationsApply => OnboardingFlow.notificationsStepApplies(
    hasRuntimePermission: _runtimePermission,
    access: _access,
    permissionRequested: _permissionRequested,
  );

  // Once on the Notifications step it stays in the dots until the flow ends.
  bool get _showNotifications =>
      _step == OnboardingStep.notifications || _notificationsApply;

  OnboardingInProgress _inProgress({
    OnboardingStep? step,
    bool? permissionRequested,
  }) => OnboardingInProgress(
    step ?? _step,
    permissionRequested: permissionRequested ?? _permissionRequested,
  );

  Future<void> _finish() async {
    if (_finished) return;
    await _write(const OnboardingDone());
    _finished = true;
    _emit();
  }

  Future<void> _write(OnboardingProgress progress) => ref
      .read(appSettingsStoreProvider)
      .write(
        OnboardingProgressCodec.settingsKey,
        OnboardingProgressCodec.encode(progress),
      );

  void _emit() {
    if (ref.mounted) state = AsyncData(_view());
  }

  OnboardingViewState _view() {
    final show = _showNotifications;
    final (position, total) = OnboardingFlow.position(
      _step,
      showNotifications: show,
    );
    return OnboardingViewState(
      step: _step,
      showNotifications: show,
      position: position,
      total: total,
      finished: _finished,
    );
  }
}
