# Testing strategy

Tests are the harness that lets LLM-generated changes be trusted. A change without tests is not done.

## Pyramid

| Level | What | Tools | Location |
|---|---|---|---|
| Unit | Domain rules: `StreakCalculator`, shield policy, schedule, garden level, metrics, LocalDate | `test` | `test/features/<f>/domain/` |
| Data | Repositories against an **in-memory Drift DB**; migrations | `drift` `NativeDatabase.memory()`, `drift_dev` schema tests | `test/features/<f>/data/`, `test/core/db/` |
| Application | Providers/notifiers with overridden repositories and a fixed `Clock` | `ProviderContainer`, `mocktail` | `test/features/<f>/application/` |
| Widget | Screens render states correctly, interactions dispatch intents | `flutter_test` | `test/features/<f>/presentation/` |
| Golden | Key visuals: Today, garden calendar, habit card, ring, flame | `alchemist` / `matchesGoldenFile` | `test/goldens/` |
| Integration | Critical flows on a device: create habit → check in → streak shows | `integration_test` | `integration_test/` |

## Rules

- Domain logic: aim for **~100% branch coverage**. The streak/shield engine uses **table-driven tests** listing (schedule, check-ins, today) → expected (streak, best, atRisk, shield level).
- Never depend on the real clock: inject `Clock` and pin dates. Include tests around month/year boundaries and DST changes.
- Widget tests use the pt-BR locale by default, plus at least one en-US smoke test per screen.
- Golden updates (`--update-goldens`) only for intended visual changes; mention it in the commit message.
- Every bug fix starts with a failing test that reproduces it.

## Commands

```bash
flutter test                         # everything except integration
flutter test --coverage              # coverage in coverage/lcov.info
flutter test test/features/streaks   # one feature
flutter test integration_test        # on emulator/device
```
