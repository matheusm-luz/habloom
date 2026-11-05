import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:habloom/features/onboarding/domain/onboarding_progress.dart';
import 'package:habloom/features/onboarding/domain/onboarding_step.dart';

void main() {
  group('OnboardingStep', () {
    test('keys are stable', () {
      expect(OnboardingStep.welcome.key, 'welcome');
      expect(OnboardingStep.streakShield.key, 'streakShield');
      expect(OnboardingStep.firstHabit.key, 'firstHabit');
      expect(OnboardingStep.notifications.key, 'notifications');
    });

    test('fromKey reads every key back and rejects unknown ones', () {
      for (final step in OnboardingStep.values) {
        expect(OnboardingStep.fromKey(step.key), step);
      }
      expect(OnboardingStep.fromKey('done'), isNull);
    });
  });

  group('OnboardingProgressCodec', () {
    test('settings key', () {
      expect(OnboardingProgressCodec.settingsKey, 'onboarding.progress');
    });

    test('encodes done', () {
      expect(
        jsonDecode(OnboardingProgressCodec.encode(const OnboardingDone())),
        {'status': 'done'},
      );
    });

    test('encodes in progress', () {
      expect(
        jsonDecode(
          OnboardingProgressCodec.encode(
            const OnboardingInProgress(
              OnboardingStep.streakShield,
              permissionRequested: true,
            ),
          ),
        ),
        {
          'status': 'inProgress',
          'step': 'streakShield',
          'permissionRequested': true,
        },
      );
    });

    test('round-trips every step and permissionRequested', () {
      final values = <OnboardingProgress>[
        const OnboardingDone(),
        for (final step in OnboardingStep.values)
          for (final requested in [false, true])
            OnboardingInProgress(step, permissionRequested: requested),
      ];
      for (final value in values) {
        expect(
          OnboardingProgressCodec.decode(OnboardingProgressCodec.encode(value)),
          value,
        );
      }
    });

    test('not started cannot be encoded', () {
      expect(
        () => OnboardingProgressCodec.encode(const OnboardingNotStarted()),
        throwsArgumentError,
      );
    });

    for (final (label, raw) in <(String, String?)>[
      ('null', null),
      ('empty', ''),
      ('not json', 'not json'),
      ('a list', '[]'),
      ('an empty object', '{}'),
      ('unknown status', '{"status":"paused"}'),
      ('status not a string', '{"status":1}'),
      ('unknown step', '{"status":"inProgress","step":"intro"}'),
      ('step missing', '{"status":"inProgress"}'),
      (
        'permissionRequested not a bool',
        '{"status":"inProgress","step":"welcome","permissionRequested":"yes"}',
      ),
    ]) {
      test('$label reads as not started', () {
        expect(
          OnboardingProgressCodec.decode(raw),
          const OnboardingNotStarted(),
        );
      });
    }

    test('missing permissionRequested reads as false', () {
      expect(
        OnboardingProgressCodec.decode(
          '{"status":"inProgress","step":"firstHabit"}',
        ),
        const OnboardingInProgress(
          OnboardingStep.firstHabit,
          permissionRequested: false,
        ),
      );
    });

    test('unknown extra fields are ignored', () {
      expect(
        OnboardingProgressCodec.decode('{"status":"done","extra":1}'),
        const OnboardingDone(),
      );
      expect(
        OnboardingProgressCodec.decode(
          '{"status":"inProgress","step":"notifications",'
          '"permissionRequested":true,"extra":[1]}',
        ),
        const OnboardingInProgress(
          OnboardingStep.notifications,
          permissionRequested: true,
        ),
      );
    });
  });
}
