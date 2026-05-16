# Operator Preferences

This file captures the **explicit, accumulated preferences** of the human operator (Julien) for how agents should behave, how the development loop should run, and what the team's house style is.

Agents working in this repo MUST read this file alongside `AGENTS.md`. When a preference here conflicts with a generic default in `AGENTS.md`, this file wins. When a preference here conflicts with a hard rule (forbidden actions, security, branch protection), the hard rule wins.

This file is maintained by the operator (or by the operator's assistant acting on their stated instructions). Each entry has:

- a short title
- the date it was added or last updated
- the preference itself, in plain language
- the rationale or the lesson learned that prompted it (optional)
- the scope: `all-projects` | `<project-name>` | `<area-of-codebase>`

Agents may propose new entries via a PR labeled `retrospective-improvement`, but only the operator approves additions or changes.

---

## Format

```markdown
### <Title>

- Added: YYYY-MM-DD
- Scope: all-projects | <project> | <area>
- Preference: <one or two sentences>
- Rationale: <optional>
```

---

## Active preferences

> Entries below are sorted newest-first. The operator's assistant appends new entries here as the operator states them.

### Template is model-agnostic

- Added: 2026-05-16
- Scope: all-projects
- Preference: The template must work identically with Claude Code, OpenAI Codex, and any future agent that respects `AGENTS.md`. Never add a tool-specific instruction without a model-agnostic equivalent.
- Rationale: We expect to switch between models per task and per cost/quality tradeoff.

### Human owns merges to main

- Added: 2026-05-16
- Scope: all-projects
- Preference: No merge to `main` without an explicit human approval click on the PR. Agents may open, update, and squash-merge via the merge queue only after a human has approved; agents must not approve their own PRs.
- Rationale: Core governance philosophy — "prototype broadly, govern centrally."

### Plain-English PR summaries are mandatory

- Added: 2026-05-16
- Scope: all-projects
- Preference: Every PR must have a non-empty "Plain-English Summary" section a non-engineer can understand. The human reviewer reads this section first.
- Rationale: The summary is what the human actually approves.


### Merge queue not used (personal account limitation)

- Added: 2026-05-16
- Scope: all-projects
- Preference: Do not depend on GitHub Merge Queue. The template currently runs on personal accounts (`jga-lu`), where merge queue is unavailable. Use sequential manual merges instead — open one PR at a time when possible, or merge in dependency order when several land together. The orchestration review (`docs/ORCHESTRATION_REVIEW_PROMPT.md`) is responsible for recommending merge order.
- Rationale: GitHub gates merge queue behind organization accounts. We can move to a free org later if concurrent-merge volume requires it.
