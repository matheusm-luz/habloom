# 0004. Feature-first folders with domain / data / application / presentation layers

- **Status:** Accepted
- **Date:** 2026-10-15

## Context

The code will be written incrementally, often by LLM agents working one spec at a time. They need an obvious place for each piece of code and rules that prevent business logic from leaking into widgets.

## Decision

Organize `lib/features/<feature>/` with four layers:

- `domain/`: pure Dart entities, value objects, rules and repository interfaces.
- `data/`: Drift tables, DAOs, mappers, repository implementations.
- `application/`: Riverpod providers and notifiers (use cases).
- `presentation/`: screens and widgets.

Shared code goes in `lib/core/` and app wiring in `lib/app/`. Dependency rules are listed in [architecture/overview.md](../architecture/overview.md) and [AGENTS.md](../../AGENTS.md).

## Alternatives considered

- **Layer-first (`lib/models`, `lib/screens`, ...):** simple at first, but scatters each feature across the tree.
- **Full Clean Architecture with use-case classes for everything:** too much ceremony for an app this size; notifiers act as use cases.

## Consequences

- Positive: features are self-contained and easy to spec, implement and test in isolation; domain rules can be tested without Flutter.
- Negative: some small features will have near-empty layers. That is acceptable: omit a layer folder if it has no content.
- Follow-up: consider an import-rule lint (e.g. `import_lint` or a custom script in CI) once the codebase grows.
