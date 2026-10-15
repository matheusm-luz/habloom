#!/usr/bin/env bash
# PostToolUse hook: format the edited file if it is a .dart file and the Dart SDK is available.
# Reads the hook JSON payload from stdin. Never fails the tool call.

payload="$(cat)"
file_path="$(printf '%s' "$payload" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
file_path="${file_path//\\\\/\\}"

case "$file_path" in
  *.g.dart|*.freezed.dart) exit 0 ;;
  *.dart) ;;
  *) exit 0 ;;
esac

command -v dart >/dev/null 2>&1 || exit 0
dart format "$file_path" >/dev/null 2>&1 || true
exit 0
