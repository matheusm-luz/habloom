---
description: Write the technical plan (HOW) for an approved spec
argument-hint: <spec number, e.g. 001>
---

Write `plan.md` for spec $ARGUMENTS following docs/specs/_template/plan.md.

1. Read the spec (it must be `Approved`; if not, stop and say so), AGENTS.md, docs/architecture/*.md and the relevant ADRs.
2. Inspect the current code under lib/ and test/ to reuse existing providers, widgets, tables and utilities.
3. Describe data model changes (schema version, migration, migration test), files per layer, providers, l10n keys (pt-BR and en-US), new dependencies with justification, and a test plan mapping **every acceptance criterion** to a test.
4. Respect the architecture rules in AGENTS.md section 4. If the plan needs to break one, propose an ADR instead.
5. Present the plan summary to the user for approval; set Status to Approved only after they agree.
