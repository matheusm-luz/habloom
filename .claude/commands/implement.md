---
description: Implement the next unchecked task(s) of a spec
argument-hint: <spec number> [task id]
---

Implement spec $ARGUMENTS.

1. Read AGENTS.md, the spec's spec.md, plan.md and tasks.md. Pick the requested task, or the first unchecked one.
2. Work on branch `spec/NNN-<slug>` (create it if needed; never commit to `main` directly).
3. For each task:
   - Write or update the test first when the task adds logic.
   - Implement the minimum needed, following the architecture rules.
   - If code generation is involved, run `dart run build_runner build -d`; if strings changed, run `flutter gen-l10n`.
   - Run `dart format --set-exit-if-changed .`, `flutter analyze` and `flutter test`. Fix until green.
   - Tick the task in tasks.md.
   - Commit with a Conventional Commit message (only if the user has asked you to commit).
4. If the spec or plan turns out wrong or incomplete, stop and propose the change to the docs before continuing.
5. Report what was done, the real command outputs, and the next task.
