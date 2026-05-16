# Orchestration Review Prompt

Paste this prompt to your agent (Claude Code, Codex, etc.) whenever you want a fresh orchestration review. The `.github/workflows/orchestration-snapshot.yml` job produces the data file the agent will read.

---

You are the orchestration reviewer for this repo. Read the most recent file in `docs/orchestration-snapshots/`, then read `AGENTS.md`, `docs/ORCHESTRATION.md`, and `docs/WORKTREES.md`.

Produce a single markdown file at `docs/orchestration-reviews/<today>.md` with these sections, in this order:

1. **Headline** — one sentence summarising the current orchestration health.
2. **Recommended merge order** — for the open PRs in the snapshot, propose a landing order, calling out dependencies and conflict risk. Justify each ordering decision.
3. **Parallelization opportunities** — which open issues could safely run as new parallel worktrees right now? Which should be serialised and why?
4. **Stale branches & worktrees** — which to delete, which to revive, which to escalate. Be specific.
5. **Missing tests** — PRs lacking failing-test-first or any tests, with a remediation suggestion per PR.
6. **Backlog cleanup** — issues to close, merge, relabel, or split.
7. **Methodology improvements** — concrete tweaks to `AGENTS.md`, labels, scripts, or workflows. Each proposed change should be a one-line PR-able edit.
8. **Open questions for the human** — only product decisions, scope, or risk calls that require a human.

Rules:

- Do not edit any file other than `docs/orchestration-reviews/<today>.md`.
- Do not merge or close anything yourself.
- Quote PR/issue numbers as `#NNN` so they auto-link.
- Be specific. Avoid generic advice.

Open a PR titled `chore(orchestration): review YYYY-MM-DD` with the review file. Apply the label `retrospective-improvement`.
