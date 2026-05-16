# Changes from v1 → v2

## Enforcement (no longer prose-only)

- Added `.github/CODEOWNERS` routing sensitive paths to `@jga-lu`.
- Added `.github/rulesets/main.json` (importable as a GitHub Ruleset): requires CODEOWNERS review, required status checks, merge queue, no force-push, no deletion.
- Added `.claude/settings.json` with deny-list (force-push, repo-deletion, secrets) and a `PreToolUse` scope-guard hook.
- Added `.codex/policy.toml` mirroring the deny-list for Codex.
- Added `.claude/hooks/scope-guard.sh` + `.ps1` — refuses edits outside `AGENT_WORKTREE_PATH`.

## CI / security

- Hardened `ci.yml`: `npm ci`, `node-version-file`, `persist-credentials: false`, `concurrency` cancellation, `merge_group` trigger, `npm audit`.
- New jobs as required status checks: `secret-scan` (gitleaks), `dependency-review`, `codeql`, `prd-gate`.
- New `dependabot.yml` (npm + github-actions, grouped, weekly).

## Human gates

- `prd-gate.yml` blocks merges until `docs/PRD.md` is non-template AND PR has `prd-approved` label.
- `launch-new-app.yml` runs under a GitHub `launch` Environment (required reviewers) and restricts the launcher actor.
- `reviewer-routing.yml` auto-assigns reviewers based on labels (`human-validation-required`, `security-privacy-review`, `integration-risk`, `conflict-high`).
- `auto-label.yml` auto-applies `conflict-low/medium/high` based on changed paths.

## Orchestration review layer

- `orchestration-snapshot.yml` runs weekly, commits `docs/orchestration-snapshots/<date>.md` with state.
- `docs/ORCHESTRATION_REVIEW_PROMPT.md` — paste-in prompt for AI to analyze the latest snapshot and write a review.

## Post-merge protocol

- `docs/POST_MERGE.md` codifies steps 8–11 from the loop (merge → clean → update roadmap → recommend next).
- `docs/ROADMAP.md` scaffold for the agent to update.

## Plain-English summaries

- `pull_request_template.md` adds a mandatory "Plain-English Summary" section.
- (Optional follow-up) a CI check that fails PRs whose summary is empty — left as a TODO comment in `prd-gate.yml` for the next iteration.

## Cross-platform

- `scripts/new-worktree.mjs`, `remove-worktree.mjs`, `list-worktrees.mjs`, `apply-github-labels.mjs` — Node CLIs that work on Codex Cloud (Linux), macOS, and Windows. PowerShell siblings retained for Windows-only users.
- `package.json` adds `engines.node` and `worktree:*` / `labels:apply` scripts.

## Reversibility

- `docs/ROLLBACK.md` with per-feature template.
- `src/lib/flags.ts` feature-flag scaffold + `VITE_FLAG_*` convention.
- Supabase migration policy updated in `supabase/README.md`.

## Documentation

- `AGENTS.md` rewritten with explicit trust tiers (autonomous / requires approval / forbidden), the escalation phrase, sensitive paths list, model-agnostic phrasing.
- `CLAUDE.md` + `.codex/AGENTS.md` are 10-line pointers — no duplicated content.
- `docs/AGENT_BRIEF_TEMPLATE.md` for per-task briefing.
- `SECURITY.md`, `CONTRIBUTING.md` added.

## Not in v2 (intentionally deferred)

- Migration to a fine-grained GitHub App for the launcher (replace PAT). The launch workflow is environment-gated now; replacing the token is a one-time follow-up.
- Empty-Plain-English-Summary CI check.
- Per-environment Netlify deploy gate split (main = preview, release = prod).

## Operator preference layer (added after initial v2 build)

- `docs/PREFERENCES.md` — living file capturing the operator's explicit preferences and lessons learned. Agents read it alongside `AGENTS.md`. Entries are dated, scoped, and conflict-resolved (preferences override defaults; hard rules override preferences).
- `AGENTS.md` updated with a new "Operator Preferences" section pointing to the file.
