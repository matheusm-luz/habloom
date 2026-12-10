# Habloom

> Grow 1% better every day.

Habloom is a habits and routines app. People create good habits, check them off every day, keep streaks alive (with a "shield" that grows as the habit matures) and watch their month bloom into a garden.

- **Platform:** Android first; iOS later from the same codebase.
- **Stack:** Flutter + Dart, Drift (SQLite), Riverpod, go_router. Local-first, no login in the MVP.
- **App language:** pt-BR (primary), en-US (secondary). Everything inside the repo (code, docs, commits) is in English.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="store/android/en-US/images/phone_screenshots/1.png" width="200" alt="Today screen with the day's habits and their streaks"></td>
    <td align="center"><img src="store/android/en-US/images/phone_screenshots/2.png" width="200" alt="Habit detail with the streak, shield and history"></td>
    <td align="center"><img src="store/android/en-US/images/phone_screenshots/3.png" width="200" alt="Agenda showing the month as a garden of flowers"></td>
    <td align="center"><img src="store/android/en-US/images/phone_screenshots/4.png" width="200" alt="Metrics screen with the overall performance chart"></td>
  </tr>
  <tr>
    <td align="center">Today</td>
    <td align="center">Habit detail</td>
    <td align="center">Agenda garden</td>
    <td align="center">Metrics</td>
  </tr>
</table>

The images are the en-US Play Store screenshots, rendered with sample data by `flutter test tool/store`; re-run it after a visible change to one of these screens.

## Status

Phase 1: MVP (Android). See the [roadmap](docs/product/roadmap.md) and the [spec index](docs/specs/README.md#index).

- **Built:** habits and Today, check-ins with streaks and shield, habit detail, agenda garden, metrics, reminders, backup export/import and first-run onboarding (specs 000–008).
- **In progress:** [spec 009](docs/specs/009-release-android/spec.md), the Android release: settings and about screens, app identity and signing, launcher icon and launch screen, Play Store listing assets and the release guide.
- **Next:** [spec 010](docs/specs/010-play-internal-testing/spec.md), publishing: the upload key and a release-signed device check, the public privacy policy, the Play Console listing and the first uploads to the internal testing track.

## Documentation map

| Area | Where |
|---|---|
| Agent / contributor rules | [AGENTS.md](AGENTS.md) |
| Product vision, features, glossary, roadmap | [docs/product/](docs/product/) |
| Design system (colors, type, icons) | [docs/design/design-system.md](docs/design/design-system.md) |
| Architecture, data model, stack, testing | [docs/architecture/](docs/architecture/) |
| Architecture Decision Records | [docs/adr/](docs/adr/) |
| Feature specs (SDD) | [docs/specs/](docs/specs/) |
| Android release (signing, version, Play Console) | [docs/release/android-release.md](docs/release/android-release.md) |

## Getting started

Requirements:

- Flutter **3.47.7** (stable), pinned in [.fvmrc](.fvmrc). With [FVM](https://fvm.app): `fvm use`.
- Android SDK and a JDK supported by the Android Gradle Plugin (JDK 17 or 21; CI uses Temurin 17). If `java` on your PATH is a different version, point Flutter at a supported one with `flutter config --jdk-dir <path>`.

```bash
flutter pub get
flutter run
```

Generated code (`*.g.dart`, `lib/l10n/gen/`, drift schema dumps) is **committed**. After changing annotated code or ARB files, regenerate and commit the result; CI fails if it is stale:

```bash
dart run build_runner build -d   # drift, riverpod, freezed
flutter gen-l10n                 # localizations
```

Quality gate before every commit:

```bash
dart format --set-exit-if-changed .
flutter analyze
dart analyze                     # also runs riverpod_lint (flutter analyze does not)
flutter test
dart run tool/check_arb_parity.dart
```

## License

Copyright (c) 2026 Matheus Monteiro da Luz. **All rights reserved.**

The source code is public to be read, not reused: it is not open source. You may view it and fork it on GitHub, but you may not copy, modify, redistribute or publish it (including in any app store), or use the Habloom name and artwork, without written permission. See [LICENSE](LICENSE).

Third-party components (Flutter, Dart packages, the Bricolage Grotesque and DM Sans fonts under the [SIL Open Font License](assets/fonts/OFL.txt), Lucide icons) keep their own licenses, listed in the app under **Settings › About Habloom › Open-source licenses**.
