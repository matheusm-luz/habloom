---
description: Verify a spec against its acceptance criteria and the Definition of Done
argument-hint: <spec number>
---

Verify spec $ARGUMENTS.

1. Run the full quality gate: `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` (and `flutter test integration_test` if a device is available).
2. For each acceptance criterion in spec.md, point to the test(s) or manual check that proves it. Mark it `[x]` only if proven.
3. Check the Definition of Done in AGENTS.md section 7: ARB parity, generated code up to date, docs updated (data-model.md, roadmap.md, specs index).
4. Report a table of AC → evidence → pass/fail. If everything passes, set the spec Status to Done and tick it in docs/product/roadmap.md.
