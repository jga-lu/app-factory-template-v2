#!/usr/bin/env bash
# PreToolUse hook: refuse edits outside the agent's declared worktree path.
# The orchestrator sets AGENT_WORKTREE_PATH when delegating a task.
# Exits 0 (allow) when the rule does not apply; exits 2 (deny) with a message otherwise.

set -euo pipefail

# Read the tool input from stdin (Claude Code passes JSON on stdin to hooks).
input=$(cat)

# If no worktree scope set, allow with a soft warning (orchestrator hasn't briefed us yet).
if [ -z "${AGENT_WORKTREE_PATH:-}" ]; then
  echo "scope-guard: AGENT_WORKTREE_PATH not set — allowing, but the orchestrator should set it." >&2
  exit 0
fi

# Try to extract a file_path from the tool input. Best-effort parsing without jq dependency.
file_path=$(printf '%s' "$input" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)
if [ -z "$file_path" ]; then
  exit 0
fi

# Resolve absolute paths.
abs_file=$(readlink -f "$file_path" 2>/dev/null || echo "$file_path")
abs_scope=$(readlink -f "$AGENT_WORKTREE_PATH" 2>/dev/null || echo "$AGENT_WORKTREE_PATH")

case "$abs_file" in
  "$abs_scope"/*|"$abs_scope")
    exit 0
    ;;
  *)
    echo "scope-guard: refusing edit outside worktree." >&2
    echo "  file:     $abs_file" >&2
    echo "  worktree: $abs_scope" >&2
    echo "  Set AGENT_WORKTREE_PATH or move the worktree before editing." >&2
    exit 2
    ;;
esac
