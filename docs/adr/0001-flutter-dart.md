# 0001. Use Flutter and Dart for the mobile app

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

Habloom launches on Android only, but should reach iOS if it succeeds, ideally without a rewrite. The UI is highly custom (garden calendar, progress ring, flame, shield, charts). Development is solo and heavily LLM-assisted.

## Decision

Build the app with **Flutter (stable channel) and Dart 3**, using Android Studio / VS Code. Target Android first; keep the code iOS-compatible from day one (no Android-only APIs outside platform-specific plugins).

## Alternatives considered

- **Kotlin + Jetpack Compose (Android only):** best native Android experience, but iOS would need a full Swift rewrite.
- **Kotlin Multiplatform + Compose Multiplatform:** shares code with iOS and is Android-native, but its iOS ecosystem and tooling are less mature, the build setup is heavier, and there are fewer examples for LLMs.
- **React Native / Expo:** viable, but custom painting and animation-heavy UI is more natural in Flutter, and JS/TS adds a bridge layer.

## Consequences

- Positive: one codebase for both platforms; pixel-level control of the UI; strong testing (widget and golden tests); a large package ecosystem.
- Negative: app size is larger than native; platform features (widgets, exact alarms) need plugins or some native code.
- Follow-ups: pin the Flutter version (FVM optional) in spec 000.
