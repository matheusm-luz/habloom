// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Drives the first-run flow and remembers it in `onboarding.progress`.
///
/// Every transition is written before the state changes, so leaving the app
/// at any point resumes at the last step shown (AC11).

@ProviderFor(OnboardingController)
final onboardingControllerProvider = OnboardingControllerProvider._();

/// Drives the first-run flow and remembers it in `onboarding.progress`.
///
/// Every transition is written before the state changes, so leaving the app
/// at any point resumes at the last step shown (AC11).
final class OnboardingControllerProvider
    extends $AsyncNotifierProvider<OnboardingController, OnboardingViewState> {
  /// Drives the first-run flow and remembers it in `onboarding.progress`.
  ///
  /// Every transition is written before the state changes, so leaving the app
  /// at any point resumes at the last step shown (AC11).
  OnboardingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingControllerHash();

  @$internal
  @override
  OnboardingController create() => OnboardingController();
}

String _$onboardingControllerHash() =>
    r'6b3746604070879c75b25ec0f15b057b8436e582';

/// Drives the first-run flow and remembers it in `onboarding.progress`.
///
/// Every transition is written before the state changes, so leaving the app
/// at any point resumes at the last step shown (AC11).

abstract class _$OnboardingController
    extends $AsyncNotifier<OnboardingViewState> {
  FutureOr<OnboardingViewState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<OnboardingViewState>, OnboardingViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OnboardingViewState>, OnboardingViewState>,
              AsyncValue<OnboardingViewState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
