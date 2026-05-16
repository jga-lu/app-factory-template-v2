# App Factory Orchestration

This document defines the reusable process for new apps. It is agent-agnostic — works with Claude Code, Codex, or any agent that respects `AGENTS.md`.

## Core philosophy

> Prototype broadly. Govern centrally. No merge to `main` without explicit human approval.

## Roles

- **Human**: defines the PRD, approves or rejects merges, reviews business outcomes, stays the final decision-maker.
- **GitHub**: source of truth — issues, branches, PRs, roadmap, tests, architecture notes.
- **AI orchestration layer**: splits work into epics → features → user stories → tasks, runs the development loop, periodically reviews orchestration health.
- **Worktree**: one worktree = one isolated execution lane.

## Lifecycle

1. PRD drafting
2. PRD human approval (`prd-approved` label applied)
3. PRD decomposition into epics, features, stories, acceptance scenarios
4. GitHub issue creation
5. Worktree and branch creation per issue (`npm run worktree:new`)
6. Dynamic agent planning per issue (agent brief committed)
7. Test-first implementation
8. Pull request opened with plain-English summary
9. Human review (CODEOWNERS-required, label-routed)
10. Merge via merge queue after CI + approvals
11. Post-merge protocol (`docs/POST_MERGE.md`): clean, update roadmap, recommend next
12. Periodic orchestration review (`docs/ORCHESTRATION_REVIEW_PROMPT.md`)
13. Retrospective and methodology improvement proposal

## PRD decomposition

Convert the PRD into work items at the smallest useful product granularity:

- Epic: a meaningful product capability area
- Feature: a user-visible function inside an epic
- Story: one independently testable behavior or workflow slice

Each story must include:

- user value
- acceptance criteria
- test scenarios
- human validation requirement
- dependencies or blockers

## Test-first policy

Start with a failing test when the behavior can be verified automatically.

Use:

- unit tests for pure business logic
- integration tests for API, auth, permissions, and data behavior
- component tests for important UI state
- end-to-end tests for critical user journeys when the app has enough surface area
- visual or manual validation for subjective UI polish

## Dynamic agent planning

For each issue, the orchestrator decides the minimum useful agent set and writes an agent brief per delegated agent (`docs/AGENT_BRIEF_TEMPLATE.md`).

Use parallel agents only when file ownership can be separated clearly. Examples:

- UI surface and backend API can proceed in parallel if the contract is defined.
- schema and service implementation can proceed in parallel if the migration interface is agreed.
- QA can run in parallel after acceptance scenarios exist.

Avoid parallel work when the next step depends on a single unresolved product or architecture decision.

## Worktree parallelism

Default to one issue, one branch, one worktree, and one pull request.

Use separate worktrees for independent issues. Use multiple agents inside one worktree only when a coordinator assigns non-overlapping ownership.

Apply labels consistently:

- `parallel-safe`: independent work that can proceed beside other issues.
- `integration-risk`: touches shared contracts, schemas, auth, routing, shared state, dependency versions, or deployment config.
- `needs-coordinator`: requires a landing order, contract owner, or cross-worktree integration plan.

Pause parallelization when contracts, schemas, UX behavior, or permission rules are unresolved.

## Pull request gate

Every PR must include:

- linked issue
- branch and worktree used
- **plain-English summary** (mandatory, non-empty)
- behavior summary
- tests added or validation performed
- screenshots or preview link for relevant UI changes
- conflict risk (auto-labeled by `.github/workflows/auto-label.yml`)
- risks and follow-ups
- human validation status when required
- recommended next task

CI must show green for: `verify`, `secret-scan`, `dependency-review`, `codeql`, `prd-gate`.

## Orchestration review layer

A scheduled workflow (`.github/workflows/orchestration-snapshot.yml`) runs weekly and commits `docs/orchestration-snapshots/<date>.md` containing: open PRs, stale branches, missing-summary PRs, blocked issues, validation-pending issues, high-conflict PRs.

The human (or an agent the human invokes) runs `docs/ORCHESTRATION_REVIEW_PROMPT.md` against the latest snapshot to produce `docs/orchestration-reviews/<date>.md` with:

- recommended merge order
- new parallelization opportunities
- stale branches to delete or revive
- missing tests to add
- backlog cleanup
- methodology improvements
- open questions for the human

Reviews land as PRs labeled `retrospective-improvement`.

## Retrospective loop

After each milestone, identify what worked, what slowed us down, agent-coordination issues, missing templates, repeated test gaps, and helpful or harmful worktree splits.

Propose improvements as a PR to the template repo. Do not silently change the global methodology.
