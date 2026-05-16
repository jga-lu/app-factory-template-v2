# Agent Brief — Issue #<n>

Copy this file to `docs/agent-briefs/issue-<n>.md` at the start of every task. Commit it to the worktree before editing code.

## Identity

- Agent role: implementation | qa | security | ux | coordinator
- Model: claude-code | codex | other
- Coordinator: <human or other agent>

## Issue

- Issue number: #<n>
- Issue title:
- Issue link:
- Linked PR (when opened):

## Worktree

- Branch: `issue-<n>-<slug>`
- Worktree path: `../worktrees/<repo>-issue-<n>-<slug>`
- `AGENT_WORKTREE_PATH` exported: yes/no

## Scope

### Owned files / modules

> Files this agent may create or modify. Be specific. Globs OK.

-
-

### Forbidden files / modules

> Files this agent must not touch, even if it seems necessary. Escalate instead.

-
-

## Objective

> One paragraph. What behavior does the user gain when this lands?

## Acceptance Criteria

>  Copy from the issue.

-
-

## Tests Required

- Unit:
- Integration:
- Component:
- E2E:
- Manual / visual:

## Risks

- Conflict risk: low | medium | high
- Integration risk: yes/no — explain:
- Reversibility: trivial | feature-flagged | needs rollback plan

## Expected Final Report

When the agent finishes, it must produce:

- Plain-English summary of behavior change (for the PR description).
- Test results.
- Diff stats and list of touched files.
- Recommended next task.
- Any escalations or open questions for the human.
