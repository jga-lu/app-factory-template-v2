# Worktree Workflow

Use Git worktrees to keep parallel agent work isolated and coherent.

Default rule:

```text
one GitHub issue = one branch = one worktree = one pull request
```

Use more than one agent inside the same worktree only when they share the same issue scope. Use separate worktrees only for independently mergeable issues.

## Naming

```text
branch: issue-<number>-<slug>
path:   ../worktrees/<repo-name>-issue-<number>-<slug>
```

## Create a worktree

Cross-platform (recommended — works on Codex Cloud Linux, Codex Desktop, Claude Code, macOS):

```bash
npm run worktree:new -- --issue 42 --slug add-session-timeout
```

The script:

- Creates the branch from latest `origin/main`.
- Creates the worktree under `../worktrees/<repo>-issue-<n>-<slug>`.
- Writes `.agent-scope` inside the worktree containing the absolute scope path.
- Prints a one-liner to `export AGENT_WORKTREE_PATH=...` for the agent to source.

Windows-only equivalent:

```powershell
.\scripts\new-worktree.ps1 -IssueNumber 42 -Slug add-session-timeout
```

## Agent ownership

Before editing, every agent must commit `docs/agent-briefs/issue-<n>.md` from `docs/AGENT_BRIEF_TEMPLATE.md` declaring:

- issue number
- branch and worktree path
- owned files or modules
- forbidden files or modules
- test or validation responsibility

The `.claude/hooks/scope-guard.sh` PreToolUse hook refuses edits outside `AGENT_WORKTREE_PATH`.

Multiple agents may work inside one worktree only when the coordinator assigns non-overlapping file ownership.

## Safe parallel work

Parallel work is safe when issues are independently mergeable and file ownership is clear.

Good candidates: independent UI screen, isolated service or utility, isolated test suite, documentation update, non-overlapping bug fix with a regression test. Label them `parallel-safe`.

## Integration-risk work

Parallel work should slow down or serialize when an issue touches shared contracts: database schema or migration changes, auth/permission/role changes, routing/navigation changes, shared state, shared design-system components, dependency upgrades, environment or deployment config changes. Label them `integration-risk`. Use `needs-coordinator` when several worktrees must land in order or share a contract.

## Sync with main

Before opening or updating a PR:

```bash
git fetch origin
git rebase origin/main
```

If conflict resolution changes product behavior, stop and ask for human validation. If it only resolves implementation overlap while preserving approved behavior, the coordinator may resolve it.

## Debugging workflow

Create a fresh worktree linked to the bug issue, reproduce, add/update a failing regression test, fix, run checks, open a PR linked to the issue.

## Cleanup after merge

```bash
npm run worktree:remove -- --issue 42 --slug add-session-timeout
```

Windows-only equivalent:

```powershell
.\scripts\remove-worktree.ps1 -IssueNumber 42 -Slug add-session-timeout
```

Do not delete another active agent's worktree. If a worktree contains uncommitted work, preserve it and ask the coordinator before cleanup.
