---
name: app-factory-launcher
description: Launch new app projects from the GitHub app-factory template (v2). Use when the user wants to start a new app, create a new app repository, duplicate the app-factory template, run the app-factory workflow from an agent shell, or get the cloud/mobile fallback for launching a project from GitHub.
---

# App Factory Launcher

## Overview

Front door for starting new apps from `jga-lu/app-factory-template-v2`. The template is the source of truth; this skill only gathers launch inputs, runs the launcher when a local shell with `gh` is available, and starts the PRD-first conversation.

## Launch decision

- Use the local launcher when the agent has a local shell, `gh` is installed, and `gh auth status` succeeds.
- Use the GitHub manual workflow fallback when the user is on phone/tablet/Codex Cloud or any environment without local `gh`.
- Never start implementation during launch. The next step after creating the repo is PRD definition or PRD review.

## Required inputs

Ask for missing values before creating anything:

- app name
- whether the repo should be private or public
- whether to clone locally or create cloud-only
- whether the PRD should start from scratch or from pasted/provided text

Defaults: owner `jga-lu`, template `jga-lu/app-factory-template-v2`, visibility `private`.

## Local desktop workflow

1. Confirm `gh auth status` works.
2. Run `scripts/launch-app-factory.ps1` (Windows) or invoke `gh repo create <owner>/<name> --template jga-lu/app-factory-template-v2 --private` directly on macOS/Linux.
3. If the user provides PRD text, write it to `docs/PRD.md` in the new clone before pushing.
4. Report the GitHub repo URL and local clone path.
5. Tell the user: "Repo created from template v2. Next we will define or review docs/PRD.md. I will not implement until the PRD is approved."

## Cloud or mobile fallback

Open `jga-lu/app-factory-template-v2` on GitHub → Actions → `Launch New App` → run the workflow. Requires the `APP_FACTORY_GITHUB_TOKEN` secret and an enabled `launch` Environment with required reviewers.

## After launch

Guide the user into the app-factory process:

1. Fill or review `docs/PRD.md`.
2. Approve the PRD (apply the `prd-approved` label).
3. Convert it into epics, features, user stories, acceptance criteria, test scenarios, and GitHub issues.
4. Use one issue, one branch, one worktree, and one pull request (`npm run worktree:new -- --issue <n> --slug <slug>`).
5. Escalate only product-facing decisions to the human.

Do not duplicate the full methodology in this skill. Read the generated repository's `AGENTS.md`, `docs/ORCHESTRATION.md`, `docs/WORKTREES.md`, and `docs/POST_MERGE.md` for the canonical process.
