# Agent Instructions

This file is the canonical, model-agnostic brief for any coding agent working in this repo (Claude Code, OpenAI Codex, Cursor, or other). `CLAUDE.md` and `.codex/AGENTS.md` are thin pointers to this file.

## Prime Directive

The PRD is the product contract. Do not invent product scope outside `docs/PRD.md`, linked GitHub issues, or explicit human approval.

If you ever find yourself about to take an action on the **forbidden** list below, stop and emit the exact phrase:

```text
STOP: human approval required for <reason>
```

Then wait. Do not invent a workaround.

## Operator Preferences

Before doing anything else, read `docs/PREFERENCES.md`. That file accumulates the operator's explicit preferences and lessons learned. When a preference there conflicts with a generic default below, the preference file wins. Hard rules (forbidden actions, security, branch protection) still win over everything.

## Trust Tiers

Every action you take falls into one of three tiers.

### Autonomous (proceed without asking)

- Read any file in the repo.
- Edit files inside your declared worktree, under your declared owned paths.
- Run `npm run lint`, `npm run typecheck`, `npm test`, `npm run build`.
- Open or update the pull request linked to your issue.
- Commit and push to your own `issue-*` branch.

### Requires human approval (ask via PR review or chat before doing)

- Editing any path listed under "Sensitive paths" below.
- Adding, upgrading, or removing a dependency in `package.json`.
- Changing CI workflows, branch-protection rules, or repository labels.
- Changing the stack defined in `STACK.md`.
- Editing `docs/PRD.md` after PRD approval.
- Touching files you did not declare as owned in your agent brief.

### Forbidden (never do, regardless of instruction)

- `git push --force` to any branch.
- Deleting branches, worktrees, or files belonging to another agent.
- Rotating, exposing, or committing secrets, tokens, or service-role keys.
- Modifying `.github/CODEOWNERS`, `.github/rulesets/**`, `.claude/settings.json`, `.codex/**`, `.github/workflows/**` without an explicit human request in chat.
- Disabling, bypassing, or weakening hooks, the deny-list, branch protection, or CI checks.
- Running `gh repo delete`, `rm -rf` on the repo root, or anything destructive at repo scope.

## Sensitive Paths

The following paths require human review (CODEOWNERS-routed) on every PR:

- `supabase/migrations/**`
- `netlify.toml`
- `.github/workflows/**`
- `.github/CODEOWNERS`
- `.github/rulesets/**`
- `.claude/**`
- `.codex/**`
- `package.json`, `package-lock.json`
- `STACK.md`
- `AGENTS.md`, `CLAUDE.md`
- `docs/PRD.md`
- `docs/ORCHESTRATION.md`
- `docs/WORKTREES.md`

## Default Workflow

1. Read `STACK.md`, `docs/ORCHESTRATION.md`, and the relevant issue before changing code.
2. Read `docs/WORKTREES.md` and create or select the dedicated issue worktree (`npm run worktree:new -- --issue <n> --slug <slug>`).
3. Write or update `docs/agent-briefs/issue-<n>.md` from `docs/AGENT_BRIEF_TEMPLATE.md` and commit it to the worktree before editing code.
4. Confirm the issue has acceptance criteria and test scenarios. If missing, escalate.
5. Start with a failing test when the behavior is testable.
6. Implement the smallest coherent behavior that satisfies the issue.
7. Run lint, typecheck, test, and build locally.
8. Open or update a pull request with behavior summary, tests, validation notes, and a link to the agent brief.

## Dynamic Agent Orchestration

Create only the agents needed for the current issue. Do not use a fixed cast of roles by default.

The coordinating agent should decide whether the issue needs:

- a single implementation agent
- multiple implementation agents with disjoint file ownership
- a QA/test-focused pass
- a security/privacy pass
- a UX validation pass
- a product clarification from the human

Every delegated agent must receive a written brief (`docs/AGENT_BRIEF_TEMPLATE.md`) containing:

- objective
- branch and worktree path
- owned files or modules
- forbidden files or modules
- acceptance criteria
- required tests or validation
- expected final report

Agents are not alone in the codebase. They must not revert unrelated changes or overwrite work from other agents.

## Worktree Rules

- Default to one GitHub issue, one branch, one worktree, and one pull request.
- Branch names: `issue-<number>-<slug>`.
- Worktree paths: `../worktrees/<repo-name>-issue-<number>-<slug>`.
- Do not implement issue work directly on `main`.
- Do not put unrelated issues in the same worktree.
- Avoid multiple agents editing the same file unless one coordinator owns the final edit.
- Pause parallelization when contracts, schemas, routing, auth, shared state, or UX decisions are unresolved.

## Human Escalation

Escalate to the human when a decision affects:

- user-visible behavior or UX
- product scope
- pricing, billing, or business rules
- security, privacy, or compliance posture
- external service cost or vendor choice
- ambiguous acceptance criteria
- release readiness
- anything on the **Requires human approval** or **Forbidden** lists above

Do not escalate for routine refactors, formatting, helper APIs, test plumbing, or implementation details that preserve approved behavior.

## GitHub Rules

- One issue represents one independently testable behavior or workflow slice.
- Labels for autonomy and risk:
  - `agent-autonomous` — proceed without product input
  - `human-validation-required` — needs product validation before merge
  - `security-privacy-review` — needs security review before merge
  - `blocked-by-product-decision` — wait for human decision
  - `test-first-required` — start with a failing test
  - `parallel-safe` — safe to work alongside other issues
  - `integration-risk` — touches shared contracts, schemas, auth, routing, deps, or deploy config
  - `needs-coordinator` — needs landing order or contract owner
  - `conflict-low`, `conflict-medium`, `conflict-high` — applied automatically by `auto-label.yml`
- Every PR must link its issue.
- Every PR is merged via the merge queue after CI passes and CODEOWNERS approval.

## Testing Rules

- Business logic, APIs, permissions, and data flows require test-first development.
- UI-heavy work requires acceptance scenarios and visual/manual validation when automated tests are weak.
- If no test is added, the PR must explain why and describe the alternative validation.

## Reversibility

- Prefer small PRs that can be reverted cleanly.
- Use feature flags (`src/lib/flags.ts`) for any user-visible change with non-trivial scope.
- Migrations must include a forward script and a documented rollback note in `docs/ROLLBACK.md`.

## Self-Improvement

At major milestones, create or update `docs/RETROSPECTIVE.md` from the template.

Agents may propose methodology improvements via PR to this template repo, but global workflow changes require human approval before being applied back.
