# 000. Project setup

- **Status:** Done
- **Roadmap:** Phase 0 ([roadmap](../../product/roadmap.md))
- **Related ADRs:** [0001](../../adr/0001-flutter-dart.md), [0002](../../adr/0002-local-first-drift.md), [0003](../../adr/0003-riverpod-go-router.md), [0004](../../adr/0004-feature-first-architecture.md), [0007](../../adr/0007-i18n-ptbr-primary-enus-secondary.md)

## Problem / goal

Create the runnable Flutter foundation that every later spec builds on, with the quality harness (lints, tests, CI, codegen) in place from the first commit, so LLM-driven work gets fast and reliable feedback.

## Scope

**In:**
- `flutter create` with org `app.habloom`, app name `habloom`, platforms **android** and **ios** (iOS folder generated but not released). Application id: `app.habloom.habloom`.
- Folder structure from [architecture/overview.md](../../architecture/overview.md) (`app/`, `core/`, `features/`, `l10n/`).
- Dependencies from [tech-stack.md](../../architecture/tech-stack.md) needed by the shell: riverpod, go_router, drift, freezed, intl, very_good_analysis, build_runner, mocktail.
- `analysis_options.yaml` with `very_good_analysis` + `riverpod_lint` / `custom_lint`; excludes for generated files.
- Theme: color tokens, Bricolage Grotesque + DM Sans bundled, `HabloomColors` ThemeExtension, spacing/radius constants ([design-system.md](../../design/design-system.md)).
- l10n: `l10n.yaml`, `app_pt.arb` (template) and `app_en.arb`, with pt-BR fallback.
- Router shell: `StatefulShellRoute` with three placeholder tabs (Hoje, Agenda, Métricas) and a bottom navigation bar using stroke icons.
- `core/time`: `Clock` + `clockProvider`, `LocalDate` value object (parse/format, plus/minus days, weekday, comparison) with unit tests.
- `core/ids`: UUIDv7 generator.
- `core/db`: empty `AppDatabase` (schemaVersion 1) wired through a provider, with an in-memory test helper.
- Android: minSdk 24, app label "Habloom", Auto Backup enabled for the DB.
- CI workflow enabled: format check, analyze, test, ARB key parity check, debug APK build.

**Out:**
- Any habit feature, final logo/app icon, notifications.

## Acceptance criteria

- [x] AC1: `flutter run` on an Android emulator shows the app with a bottom bar of three tabs; switching tabs keeps each tab's state.
- [x] AC2: With the device in Portuguese, labels are in pt-BR; in English, labels are in en-US; in any other language, labels are in pt-BR.
- [x] AC3: Text uses Bricolage Grotesque (titles) and DM Sans (body); background is `#FBF7F0`.
- [x] AC4: `dart format --set-exit-if-changed .`, `flutter analyze` (0 issues) and `flutter test` pass locally and in CI.
- [x] AC5: `LocalDate` has unit tests covering month/year boundaries, leap years and weekday computation.
- [x] AC6: A widget test boots the app with an in-memory DB and a fixed clock and finds the three tabs.
- [x] AC7: CI fails when `app_pt.arb` and `app_en.arb` have different keys.

## Open questions

- None.

## Changelog

- 2026-10-15: created and approved with the architecture decisions.
- 2026-10-15: resolved the application id open question — `app.habloom` (package `app.habloom.habloom`).
- 2026-10-15: implemented T1-T12 and T14. AC1, AC3 confirmed on an Android emulator and by widget tests; AC2 by unit tests (7 locales) plus widget tests (pt_BR / en_US / de_DE); AC5, AC6 by the test suite. Local gate green: format unchanged, `flutter analyze` and `dart analyze` 0 issues, 91 tests passing, debug APK built. AC4 and AC7 wait for the first CI run (T13).
- 2026-10-16: CI run on PR #1 green (all 12 steps, including the generated-code staleness check on Ubuntu). AC4 proven locally and in CI; AC7 proven by the parity step running in CI plus the tool exiting 1 on a mismatch. Spec done.
