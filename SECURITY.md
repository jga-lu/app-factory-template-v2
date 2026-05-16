# Security

## Reporting

Report suspected vulnerabilities privately to the repository owner. Do not open public issues for security problems.

## Secrets

- Never commit real secrets. The `.gitignore` excludes `.env*` (except `.env.example`).
- Service-role keys (Supabase, etc.) live only in Netlify environment variables or a server-side secret manager. They never appear with a `VITE_` prefix or anywhere in `src/`.
- GitHub Push Protection should be enabled at the org level (Settings → Code security).
- The CI workflow runs gitleaks on every PR.

## Agent guardrails

- `.claude/settings.json` enforces a deny-list and a `PreToolUse` scope guard.
- `.codex/policy.toml` mirrors the deny-list and protected-paths for Codex.
- `.github/CODEOWNERS` + branch protection (`/.github/rulesets/main.json`) require human review for every PR touching sensitive paths.

## Dependencies

- `dependabot.yml` opens weekly PRs grouped by ecosystem.
- CI runs `actions/dependency-review-action` on every PR with `fail-on-severity: high`.
- CI runs `npm audit --audit-level=high` (non-blocking but visible).

## Code analysis

- CI runs `github/codeql-action` for JavaScript/TypeScript on every PR and push to `main`.
