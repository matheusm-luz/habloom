# NNN. Feature title: tasks

- **Plan:** [plan.md](plan.md)

Rules: do tasks in order; each task ends with the quality gate green (`dart format --set-exit-if-changed . && flutter analyze && flutter test`); tick the box only after verifying; one Conventional Commit per task (or a few small ones).

- [ ] T1. <short imperative title>
  - Do: ...
  - Verify: <test or command that proves it>
- [ ] T2.
- [ ] T3. Final: run `/verify NNN`, check all acceptance criteria in spec.md, update docs and statuses.
