# Stack Profile

This file is the project-specific stack contract. Keep it current before planning or implementation. Changes require human approval (see `AGENTS.md`).

## Default Stack

- Frontend: React + Vite + TypeScript
- Styling: CSS modules or scoped app CSS unless a project-specific design system is approved
- Backend services: Supabase
- Database: Supabase Postgres
- Auth: Supabase Auth
- Storage: Supabase Storage
- Realtime: Supabase Realtime when product requirements justify it
- Hosting: Netlify
- Serverless functions: Netlify Functions by default; Supabase Edge Functions only when close database/auth coupling is useful
- Source control and workflow: GitHub issues, pull requests, branch protection ruleset (`.github/rulesets/main.json`), merge queue, GitHub Actions

## Change Policy

Stack changes require human approval when they affect:

- deployment provider
- database provider
- auth provider
- paid services
- company-wide standards
- long-term maintainability

Routine library additions are allowed when they are small, justified by the issue, and documented in the pull request. Dependabot opens grouped PRs weekly; CI runs `actions/dependency-review-action` and fails on high-severity advisories.

## Environment Variables

Required for local development and Netlify:

- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Add server-only secrets only to Netlify environment variables or the relevant secret manager. Never expose service-role keys to the browser. ESLint blocks `SERVICE_ROLE` identifiers/strings in `src/`.

## Feature Flags

Add flags in `src/lib/flags.ts` and toggle via `VITE_FLAG_<NAME>` environment variables. Use flags for any user-visible change with non-trivial scope.
