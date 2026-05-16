#!/usr/bin/env bash
# One-shot publisher: turns this local folder into a public/private GitHub template repo
# with branch-protection ruleset, labels, launch Environment, and required secrets.
#
# Requirements:
#   - gh CLI installed and authenticated (gh auth status)
#   - jq installed
#   - run from the repo root
#
# Usage:
#   ./scripts/publish-template.sh --owner jga-lu --name app-factory-template-v2 [--public]

set -euo pipefail

OWNER=""
NAME=""
VISIBILITY="--private"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --owner) OWNER="$2"; shift 2 ;;
    --name)  NAME="$2";  shift 2 ;;
    --public) VISIBILITY="--public"; shift ;;
    --private) VISIBILITY="--private"; shift ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

[[ -z "$OWNER" || -z "$NAME" ]] && { echo "Usage: $0 --owner <owner> --name <name> [--public|--private]"; exit 1; }
command -v gh >/dev/null || { echo "gh CLI is required"; exit 1; }
command -v jq >/dev/null || { echo "jq is required"; exit 1; }
# --- Safety guard: refuse to run outside the template folder ---
if [ ! -f AGENTS.md ] || [ ! -d .github ] || [ ! -f package.json ]; then
  echo "ERROR: this script must be run from the unzipped app-factory-template-v2 folder." >&2
  echo "  Current dir: $(pwd)" >&2
  echo "  Expected files in current dir: AGENTS.md, package.json, .github/" >&2
  echo "  cd into the unzipped template folder and try again." >&2
  exit 1
fi

gh auth status >/dev/null

REPO="$OWNER/$NAME"
echo "==> Creating repo $REPO"
gh repo create "$REPO" $VISIBILITY --description "App factory template v2 — PRD-first, agent-orchestrated, governance-enforced." --disable-wiki

echo "==> Initialising local git and pushing"
if [ ! -d .git ]; then
  git init -b main
fi
git add -A
git -c user.email="bot@local" -c user.name="publish-template" commit -m "Initial template v2" || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
git push -u origin main

echo "==> Marking as template repo"
gh repo edit "$REPO" --template

echo "==> Enabling secret scanning + push protection"
gh api -X PATCH "repos/$REPO" -f security_and_analysis.secret_scanning.status=enabled -f security_and_analysis.secret_scanning_push_protection.status=enabled || \
  echo "    (skip: requires Advanced Security on private repos; public repos get it free)"

echo "==> Applying labels"
node scripts/apply-github-labels.mjs --repo "$REPO"

echo "==> Importing branch ruleset for main"
gh api -X POST "repos/$REPO/rulesets" --input .github/rulesets/main.json >/dev/null

echo "==> Creating 'launch' Environment with required reviewer ($OWNER)"
REVIEWER_ID=$(gh api "users/$OWNER" --jq '.id')
gh api -X PUT "repos/$REPO/environments/launch" \
  -F "wait_timer=0" \
  -F "reviewers[][type]=User" \
  -F "reviewers[][id]=$REVIEWER_ID" >/dev/null

echo "==> Setting APP_FACTORY_GITHUB_TOKEN secret"
echo "Paste a fine-grained PAT scoped to $OWNER with Administration:write + Contents:write + Issues:write."
read -s -p "Token: " TOKEN
echo
echo -n "$TOKEN" | gh secret set APP_FACTORY_GITHUB_TOKEN --repo "$REPO" --body -

echo
echo "Done."
echo "Template URL: https://github.com/$REPO"
echo
echo "Verify in Settings:"
echo "  - General → 'Template repository' is checked"
echo "  - Rules → Rulesets → 'main-branch-protection' is active"
echo "  - Environments → 'launch' has you as required reviewer"
echo "  - Secrets → APP_FACTORY_GITHUB_TOKEN is set"
echo "  - Code security → Secret scanning + Push protection enabled"
