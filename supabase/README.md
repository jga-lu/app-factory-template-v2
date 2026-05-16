# Supabase

This directory holds Supabase migrations and (optionally) Edge Function source.

## Migration policy

- Forward-only. Migrations are append-only and run in order.
- Every migration that adds, drops, or transforms columns or constraints MUST also have an entry in `docs/ROLLBACK.md` describing how to revert behavior (feature flag, data preservation, manual rollback SQL, etc.).
- Destructive changes (drop column, drop table) require human approval and a feature flag for any user-visible effect that depends on the change.
- Migrations are a `sensitive path` in `CODEOWNERS` — every PR touching `supabase/migrations/**` requires human review.
