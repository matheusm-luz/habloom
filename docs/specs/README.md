# Specs: spec-driven development workflow

Every feature is built from a spec folder: `docs/specs/NNN-<slug>/`. `NNN` is a zero-padded sequence (see [roadmap](../product/roadmap.md)).

```
docs/specs/NNN-slug/
  spec.md    # WHAT and WHY: user stories, rules, acceptance criteria. No implementation details.
  plan.md    # HOW: files, data model changes, providers, screens, tests, risks.
  tasks.md   # Ordered, small, verifiable checklist derived from plan.md.
```

Templates: [_template/](_template/).

## Lifecycle

| Step | Output | Command (Claude Code) | Gate |
|---|---|---|---|
| 1. Specify | `spec.md` (Status: Draft → Approved) | `/spec <idea>` | Human approves; open questions resolved |
| 2. Plan | `plan.md` | `/plan NNN` | Follows AGENTS.md rules and ADRs; human approves |
| 3. Break down | `tasks.md` | `/tasks NNN` | Each task ≤ ~1 hour, has its own verification |
| 4. Implement | Code + tests, one task at a time, ticked in `tasks.md` | `/implement NNN` | Quality gate green after each task |
| 5. Verify | Acceptance criteria checked, Status: Done | `/verify NNN` | Definition of Done (AGENTS.md §7) |

## Rules

- One spec = one branch (`spec/NNN-slug`) = one PR (or a small series).
- Specs are living documents: if reality differs, update the spec first (and note it in a **Changelog** section).
- A spec that changes architecture must reference or create an ADR.
- Acceptance criteria are written as testable statements (Given / When / Then is welcome) and should map to tests.
- Keep specs short. Link to [features](../product/features.md), the [glossary](../product/glossary.md) and the [data model](../architecture/data-model.md) instead of repeating them.

## Status values

`Draft` → `Approved` → `In progress` → `Done` (or `Dropped`).

## Index

| Spec | Status |
|---|---|
| [000-project-setup](000-project-setup/spec.md) | Done |
| [001-habits-and-today](001-habits-and-today/spec.md) | Done |
| [002-checkins-streaks-shield](002-checkins-streaks-shield/spec.md) | Done |
| [003-habit-detail](003-habit-detail/spec.md) | Done |
| [004-agenda-garden](004-agenda-garden/spec.md) | Done |
| [005-metrics](005-metrics/spec.md) | Done |
| [006-reminders](006-reminders/spec.md) | Done |
| [007-backup](007-backup/spec.md) | Done |
| [008-onboarding](008-onboarding/spec.md) | Done |
| [009-release-android](009-release-android/spec.md) | In progress |
| [010-play-internal-testing](010-play-internal-testing/spec.md) | Approved |
