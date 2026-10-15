@AGENTS.md

## Claude Code specifics

- Use the SDD slash commands in `.claude/commands/`: `/spec <idea>`, `/plan <NNN>`, `/tasks <NNN>`, `/implement <NNN>`, `/verify <NNN>`.
- A PostToolUse hook formats edited `.dart` files automatically (`.claude/hooks/format-dart.sh`); it does nothing if the Dart SDK is not on PATH.
- Before claiming a task is done, run the Definition of Done checks from AGENTS.md section 7 and report their real output.
- Prefer reading the relevant spec and ADRs over guessing; if something is ambiguous, ask instead of inventing product rules.
