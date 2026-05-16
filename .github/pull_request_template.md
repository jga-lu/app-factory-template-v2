## Linked Issue

Closes #

## Plain-English Summary

> Required. Write 2–5 sentences a non-engineer can read.
> What changed for the user? What will they see or notice? What didn't change?

## Worktree And Branch

- Branch:
- Worktree:
- Agent brief: `docs/agent-briefs/issue-<n>.md`
- Issue scope respected: Yes/No

## Tests And Validation

- [ ] Failing test was added first where applicable
- [ ] Unit tests pass
- [ ] Integration/component tests pass where applicable
- [ ] Build passes
- [ ] UI screenshot or preview link included when relevant

## Human Validation

- [ ] Not required
- [ ] Required and requested
- [ ] Completed

## Conflict Risk

> Will be auto-labeled by `.github/workflows/auto-label.yml`. Set manually if you disagree.

- [ ] Low: isolated files or behavior
- [ ] Medium: touches shared components, contracts, or routing
- [ ] High: touches schema, auth, permissions, dependencies, or deployment config

## Sensitive Paths Touched

> If any sensitive path is touched, explain why and link to the human approval (chat message, issue comment).

- [ ] None
- [ ] Yes — list:

## Risks And Follow-Ups

> List risks, tradeoffs, follow-up issues, and the AI's recommended next task after this merges.

## Post-Merge Checklist (AI completes after human approval)

- [ ] Squash-merged via merge queue
- [ ] Branch deleted
- [ ] Worktree removed (`npm run worktree:remove -- --issue <n> --slug <slug>`)
- [ ] Issue closed
- [ ] `docs/ROADMAP.md` updated
- [ ] Next task recommended (issue link or comment):
