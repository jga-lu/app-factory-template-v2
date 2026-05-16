# Codex Agent Instructions

Codex: read the repo-root `AGENTS.md` for the canonical, model-agnostic instructions for this repo. Everything in `AGENTS.md` applies to you.

Codex-specific notes:

- The `.codex/policy.toml` file lists denied commands and protected paths. Honor it.
- When you start work on an issue, the `npm run worktree:new` script sets `AGENT_WORKTREE_PATH`. Stay inside that path.
- Use the exact escalation phrase `STOP: human approval required for <reason>` when you hit a forbidden action.
