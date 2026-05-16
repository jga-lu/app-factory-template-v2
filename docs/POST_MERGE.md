# Post-Merge Protocol

After the human approves and the PR merges via the merge queue, the agent that owned the PR is responsible for steps 1–6 below.

1. **Confirm merge.** Verify the PR is closed and the squash commit is on `main`.
2. **Delete the branch.** `git push origin --delete issue-<n>-<slug>` (the merge-queue auto-delete usually handles this; verify).
3. **Remove the worktree.** `npm run worktree:remove -- --issue <n> --slug <slug>`.
4. **Close the issue.** The PR's `Closes #<n>` reference handles this automatically; verify.
5. **Update the roadmap.** Edit `docs/ROADMAP.md`: move the story from "In progress" to "Shipped" with the merge date and PR link.
6. **Recommend the next task.** Post a comment on the closed issue:
   - Suggested next issue (existing) OR
   - Suggested new issue to open (title + 1-sentence rationale).
   - Flag any newly-revealed integration risks for the coordinator.

If any of these steps fail, open a `chore` issue describing the failure rather than leaving the loop half-finished.
