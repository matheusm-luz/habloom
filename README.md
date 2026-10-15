# Habloom

> Grow 1% better every day.

Habloom is a habits and routines app. People create good habits, check them off every day, keep streaks alive (with a "shield" that grows as the habit matures) and watch their month bloom into a garden.

- **Platform:** Android first; iOS later from the same codebase.
- **Stack:** Flutter + Dart, Drift (SQLite), Riverpod, go_router. Local-first, no login in the MVP.
- **App language:** pt-BR (primary), en-US (secondary). Everything inside the repo (code, docs, commits) is in English.

## Status

Phase 0: architecture and documentation are defined. The Flutter project has not been scaffolded yet; see [docs/specs/000-project-setup](docs/specs/000-project-setup/spec.md).

## Documentation map

| Area | Where |
|---|---|
| Agent / contributor rules | [AGENTS.md](AGENTS.md) |
| Product vision, features, glossary, roadmap | [docs/product/](docs/product/) |
| Design system (colors, type, icons) | [docs/design/design-system.md](docs/design/design-system.md) |
| Architecture, data model, stack, testing | [docs/architecture/](docs/architecture/) |
| Architecture Decision Records | [docs/adr/](docs/adr/) |
| Feature specs (SDD) | [docs/specs/](docs/specs/) |

## Getting started (once 000-project-setup is done)

```bash
flutter pub get
dart run build_runner build -d
flutter run
```

Quality gate before every commit:

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```
