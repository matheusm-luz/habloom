---
description: Create or refine a feature spec (WHAT/WHY) in docs/specs/NNN-slug/spec.md
argument-hint: <feature idea or existing spec number>
---

You are writing a **spec** for Habloom following docs/specs/README.md.

Input: $ARGUMENTS

1. Read AGENTS.md, docs/product/features.md, docs/product/glossary.md, docs/product/roadmap.md and the related ADRs.
2. If the input is an existing spec number, open that spec and refine it. Otherwise pick the next free `NNN` (match the roadmap when possible) and copy docs/specs/_template/spec.md into `docs/specs/NNN-<slug>/spec.md`.
3. Fill in the problem, user stories, scope in/out, rules (using glossary terms), UX states, pt-BR copy and **testable acceptance criteria**.
4. Do not include implementation details (files, classes, packages): those belong in plan.md.
5. List every ambiguity under "Open questions" and **ask the user** about each one before setting Status to Approved.
6. Update the index table in docs/specs/README.md.
