# CLAUDE.md

Claude Code: read `AGENTS.md` for the canonical, model-agnostic instructions for this repo. Everything in `AGENTS.md` applies to you.

Highlights specific to Claude Code:

- The `.claude/settings.json` file enforces a deny-list and a `PreToolUse` hook (`.claude/hooks/scope-guard.sh` or `.ps1`) that blocks edits outside your declared worktree path. Do not propose changes to those files without explicit human request.
- When you start work on an issue, set the environment variable `AGENT_WORKTREE_PATH` to your worktree's absolute path so the scope-guard hook can verify edits stay inside it. The `npm run worktree:new` script sets this for you.
- Use the exact escalation phrase `STOP: human approval required for <reason>` when you hit a forbidden action. Do not invent workarounds.
