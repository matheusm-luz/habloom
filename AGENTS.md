# AGENTS.md

Canonical instructions for any AI agent (Claude Code, Codex, Cursor, etc.) and human contributor working on Habloom. Read this file first, then the docs it points to.

## 1. What this project is

Habloom is a local-first habits app ("grow 1% better every day"), Android first, iOS later. Product context: [docs/product/vision.md](docs/product/vision.md). Terms: [docs/product/glossary.md](docs/product/glossary.md).

## 2. Stack (do not change without a new ADR)

| Concern | Choice |
|---|---|
| Language / UI | Dart 3, Flutter (stable channel) |
| Local database | Drift (SQLite) |
| State + DI | Riverpod with `riverpod_generator` |
| Navigation | go_router (`StatefulShellRoute` for bottom nav) |
| Models | freezed + json_serializable |
| Charts | fl_chart; custom visuals with `CustomPainter` |
| Notifications | flutter_local_notifications + timezone |
| i18n | flutter gen-l10n, ARB files, **pt-BR primary**, en-US secondary |
| Lints | very_good_analysis |

Details and version policy: [docs/architecture/tech-stack.md](docs/architecture/tech-stack.md). Decisions: [docs/adr/](docs/adr/).

## 3. Commands

```bash
flutter pub get                          # install dependencies
dart run build_runner build -d           # generate drift/freezed/riverpod code
dart run build_runner watch -d           # same, in watch mode
flutter gen-l10n                         # regenerate localizations
dart format .                            # format
dart format --set-exit-if-changed .      # format check (CI)
flutter analyze                          # static analysis (must be 0 issues)
flutter test                             # unit + widget + golden tests
flutter test --update-goldens            # only when a visual change is intended
flutter test integration_test            # integration tests (device/emulator)
flutter build apk --release              # release build
```

## 4. Architecture rules (enforced in review)

Full description: [docs/architecture/overview.md](docs/architecture/overview.md).

1. **Feature-first** folders under `lib/features/<feature>/` with layers `domain/`, `data/`, `application/`, `presentation/`.
2. `domain/` is **pure Dart**: no imports from `package:flutter`, `drift`, `riverpod` or `data/`.
3. `presentation/` never imports Drift or DAOs. It talks to `application/` providers only.
4. Features do not import each other's `data/` or `presentation/`; share via `domain/` types or `core/`.
5. Streaks, shield state, garden levels and metrics are **derived from check-ins**. They are never the source of truth in the DB.
6. Dates for check-ins are **local calendar dates** (`LocalDate`), never `DateTime` timestamps. Use the injected `Clock`; never call `DateTime.now()` outside `core/time/`.
7. Every DB row has `id` (UUIDv7 string), `createdAt`, `updatedAt`, `deletedAt` (soft delete). Never hard-delete user data.
8. Every schema change bumps `schemaVersion` and ships a migration plus a migration test.
9. No user-facing string literals in widgets: add keys to `lib/l10n/app_pt.arb` **and** `app_en.arb`.
10. Colors, typography, spacing and radii come from the theme tokens in `lib/app/theme/`. No raw hex in widgets.
11. Stroke (outline) icons only. No emoji in the UI.

## 5. Language

- Code, identifiers, comments, docs, specs, ADRs, commit messages, PRs: **English**.
- App UI: **pt-BR is the template/primary locale**, en-US is the secondary translation.

## 6. Workflow: spec-driven development

Every feature follows [docs/specs/README.md](docs/specs/README.md):

`spec.md` (what & why) → `plan.md` (how) → `tasks.md` (ordered steps) → implement → verify.

- Never implement without an approved `spec.md` and `plan.md` in `docs/specs/NNN-<slug>/`.
- Work task by task; tick the checkbox in `tasks.md` when a task is done and verified.
- If implementation reveals the spec is wrong, update the spec first, then the code.
- Architectural changes need an ADR (`docs/adr/NNNN-title.md`, from [the template](docs/adr/0000-template.md)).

Slash commands (Claude Code): `/spec`, `/plan`, `/tasks`, `/implement`, `/verify` in [.claude/commands/](.claude/commands/).

## 7. Definition of Done

A task or feature is done only when all are true:

- [ ] `dart format --set-exit-if-changed .` passes
- [ ] `flutter analyze` reports 0 issues
- [ ] `flutter test` passes; new domain logic has unit tests, new screens have widget tests
- [ ] Generated code is up to date (`build_runner`, `gen-l10n`)
- [ ] New strings exist in both ARB files
- [ ] Acceptance criteria in `spec.md` are checked
- [ ] Docs updated if behaviour, data model or architecture changed

## 8. Git

- Conventional Commits: `feat(habits): add habit creation form`, `fix(streaks): ...`, `docs(adr): ...`.
- Small commits, one logical change each. Branch per spec: `spec/NNN-<slug>`.
- Do not commit generated secrets, keystores or `key.properties`.
