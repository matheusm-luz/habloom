---
description: Break an approved plan into small, ordered, verifiable tasks
argument-hint: <spec number>
---

Create `tasks.md` for spec $ARGUMENTS from docs/specs/_template/tasks.md.

1. Read spec.md and plan.md (plan must be Approved).
2. Produce ordered tasks of roughly an hour or less each. Order: domain (with tests) → data (with tests and migration) → application → presentation → l10n → goldens/integration → final verification.
3. Each task has a "Do" and a "Verify" line naming the exact test or command.
4. Prefer test-first: a task that adds logic starts by writing the failing test.
