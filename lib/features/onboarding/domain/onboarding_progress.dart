import 'dart:convert';

import 'package:habloom/features/onboarding/domain/onboarding_step.dart';
import 'package:meta/meta.dart';

/// How far this device has gone through the first-run flow.
@immutable
sealed class OnboardingProgress {
  const new();
}

/// The flow has never started on this device (nothing stored).
final class OnboardingNotStarted extends OnboardingProgress {
  const new();

  @override
  bool operator ==(Object other) => other is OnboardingNotStarted;

  @override
  int get hashCode => (OnboardingNotStarted).hashCode;

  @override
  String toString() => 'OnboardingNotStarted()';
}

/// The flow started and was left at [step].
///
/// [permissionRequested] is `true` once the habit form asked for the
/// notification permission, so the Notifications step no longer applies.
final class OnboardingInProgress extends OnboardingProgress {
  const new(this.step, {required this.permissionRequested});

  final OnboardingStep step;
  final bool permissionRequested;

  @override
  bool operator ==(Object other) =>
      other is OnboardingInProgress &&
      other.step == step &&
      other.permissionRequested == permissionRequested;

  @override
  int get hashCode => Object.hash(step, permissionRequested);

  @override
  String toString() =>
      'OnboardingInProgress(${step.key}, '
      'permissionRequested: $permissionRequested)';
}

/// The flow was finished or skipped; it never shows again on this device.
final class OnboardingDone extends OnboardingProgress {
  const new();

  @override
  bool operator ==(Object other) => other is OnboardingDone;

  @override
  int get hashCode => (OnboardingDone).hashCode;

  @override
  String toString() => 'OnboardingDone()';
}

/// Reads and writes [OnboardingProgress] as the JSON stored in
/// `app_settings` under [settingsKey].
abstract final class OnboardingProgressCodec {
  /// The `app_settings` key. Device-local: never exported.
  static const String settingsKey = 'onboarding.progress';

  static const _status = 'status';
  static const _step = 'step';
  static const _permissionRequested = 'permissionRequested';
  static const _done = 'done';
  static const _inProgress = 'inProgress';

  /// The JSON text for [progress]. [OnboardingNotStarted] is the absence of
  /// a value, so it cannot be encoded.
  static String encode(OnboardingProgress progress) => switch (progress) {
    OnboardingNotStarted() => throw ArgumentError.value(
      progress,
      'progress',
      'not started is stored as no value',
    ),
    OnboardingDone() => jsonEncode({_status: _done}),
    OnboardingInProgress(:final step, :final permissionRequested) => jsonEncode(
      {
        _status: _inProgress,
        _step: step.key,
        _permissionRequested: permissionRequested,
      },
    ),
  };

  /// The progress stored as [raw]. A missing or malformed value reads as
  /// [OnboardingNotStarted].
  static OnboardingProgress decode(String? raw) {
    if (raw == null || raw.isEmpty) return const OnboardingNotStarted();
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return const OnboardingNotStarted();
    }
    if (json is! Map<String, Object?>) return const OnboardingNotStarted();
    switch (json[_status]) {
      case _done:
        return const OnboardingDone();
      case _inProgress:
        final stepKey = json[_step];
        final step = stepKey is String ? OnboardingStep.fromKey(stepKey) : null;
        if (step == null) return const OnboardingNotStarted();
        final requested = json[_permissionRequested] ?? false;
        if (requested is! bool) return const OnboardingNotStarted();
        return OnboardingInProgress(step, permissionRequested: requested);
      default:
        return const OnboardingNotStarted();
    }
  }
}
