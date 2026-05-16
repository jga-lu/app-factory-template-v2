# Rollback Notes

Every change that touches user-visible behavior, schema, auth, billing, or external integrations must have a rollback plan recorded here.

## Format

For each shipped feature with non-trivial blast radius, add a section:

```
## <feature-or-PR-title> (#<PR>)

- Shipped: YYYY-MM-DD
- Feature flag: `flags.<flag-name>` (default off / on)
- Migration: forward `supabase/migrations/<file>.sql`; rollback `supabase/migrations/<file>.rollback.sql` or migration note
- Rollback procedure:
  1. Toggle the feature flag off via <where>.
  2. If schema is involved, run the rollback migration after confirming no data depends on the new columns.
  3. Revert the merge commit if behavior change cannot be flagged off.
- Verification:
  - Smoke test:
  - Observability check:
```

## Defaults

- Feature flags live in `src/lib/flags.ts`.
- Forward-only migrations must include a rollback note even when destructive (drop column, etc.) — explain the data-preservation plan.
- Reverting a merged PR is a last resort; prefer flag toggles.
