# App Factory Template — v2

Reusable starter for PRD-first, test-first, agent-orchestrated app development. Model-agnostic: works with Claude Code, OpenAI Codex, Cursor, or any agent that reads `AGENTS.md`.

## Core philosophy

> Prototype broadly. Govern centrally. No merge to `main` without explicit human approval.

## What's in here

- Default React + Vite + TypeScript app shell.
- Supabase + Netlify integration placeholders.
- Issue templates, PR template (with mandatory plain-English summary), label set.
- CI: lint, typecheck, test, build, **gitleaks, dependency-review, CodeQL, PRD gate**.
- Branch protection ruleset (`.github/rulesets/main.json`) requiring CODEOWNERS approval + merge queue.
- Agent-side guardrails: `.claude/settings.json` (deny-list + PreToolUse scope guard), `.codex/policy.toml`.
- Cross-platform worktree scripts (Node mjs) + PowerShell siblings.
- Orchestration review layer (weekly snapshot + on-demand review prompt).
- Post-merge protocol, rollback notes, feature-flag scaffold.

## Start a new app

1. Create a new repository from this template.
2. Open the new repo. Read `AGENTS.md`.
3. Fill `docs/PRD.md` (from `docs/PRD_TEMPLATE.md`).
4. Apply the `prd-approved` label once a human approves the PRD.
5. Convert the PRD into epics, features, stories, and GitHub issues.
6. `npm run worktree:new -- --issue <n> --slug <slug>` per active issue.
7. Work issue by issue with test-first implementation and PR-based review.

## Launcher

- Codex Desktop / Claude Code with shell: install the `app-factory-launcher` skill, or just invoke `npm run worktree:new`.
- GitHub web/phone/tablet: Actions tab → `Launch New App`. The workflow runs under a GitHub `launch` Environment with required reviewers.

## Default stack

- React + Vite + TypeScript
- Supabase (auth, Postgres, storage, realtime)
- Netlify (hosting, deploy previews, functions)
- GitHub (issues, PRs, branch protection, merge queue, Actions)

## Human validation

Humans validate product-level decisions only:

- PRD approval (`prd-approved` label).
- UX flows and visible behavior.
- Business rules and scope tradeoffs.
- Security/privacy posture.
- Launch readiness.

Routine technical increments run through agents, tests, CI, and PR review with CODEOWNERS routing the sensitive paths back to the human.

## Files worth knowing

- `AGENTS.md` — canonical instructions for any agent (the source of truth).
- `CLAUDE.md`, `.codex/AGENTS.md` — thin pointers for tool-specific runtimes.
- `docs/ORCHESTRATION.md` — how the factory works end-to-end.
- `docs/WORKTREES.md` — parallel-work rules.
- `docs/POST_MERGE.md` — what the agent does after a PR merges.
- `docs/AGENT_BRIEF_TEMPLATE.md` — per-task agent brief.
- `docs/ORCHESTRATION_REVIEW_PROMPT.md` — paste-in prompt for periodic orchestration review.
- `docs/ROLLBACK.md` — rollback notes per shipped feature.
- `CHANGELOG-V2.md` — what changed from v1 to v2.


## Publish this folder as a GitHub template

Run once, after `gh auth login`:

```bash
./scripts/publish-template.sh --owner jga-lu --name app-factory-template-v2
```

Windows:

```powershell
.\scripts\publish-template.ps1 -Owner jga-lu -Name app-factory-template-v2
```

The script creates the repo, marks it as a template, imports the branch-protection ruleset, applies the labels, creates the `launch` Environment with you as required reviewer, and prompts for the launcher PAT.
