# Contributing

This repo is operated by a human + AI agents. The contribution path is the same for both, with one extra step for agents.

## Quick start

1. Pick an issue with acceptance criteria filled in.
2. Run `npm run worktree:new -- --issue <n> --slug <slug>`.
3. Read `AGENTS.md`.
4. Open a draft PR early. Keep PRs small.
5. Mark the PR ready for review when the merge queue would accept it (lint, typecheck, test, build, security checks green).
6. Squash-merge via the merge queue after CODEOWNERS approval.
7. Follow `docs/POST_MERGE.md`.

## For human contributors

- Treat the PR as the only place product behavior changes. No off-PR edits to `main`.
- Approve PRs in chunks with explicit comments. The Plain-English Summary section in the PR is what you're really approving.

## For AI agents

- Read `AGENTS.md` first.
- Copy `docs/AGENT_BRIEF_TEMPLATE.md` to `docs/agent-briefs/issue-<n>.md` and fill it in before touching code.
- Export `AGENT_WORKTREE_PATH` to your worktree path so the scope-guard hook works (the `worktree:new` script does this).
- When you hit a forbidden action, emit the exact phrase `STOP: human approval required for <reason>` and wait.
