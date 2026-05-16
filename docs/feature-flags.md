# Feature flags

Feature flags let us merge unfinished work to `main` without releasing it, decoupling "merged to QA" from "shipped to prod." This solves two specific problems:

- **Branch pollution** — code merged to `main` (and live in QA) but not yet released no longer poisons branches cut after it, because the new code is dormant behind a flag.
- **Release coupling** — small fixes can be tagged and shipped to prod while a larger in-flight feature sits on `main`, disabled.

We use [PostHog feature flags](https://posthog.com/docs/feature-flags). Flags are declared in `flags.yml` at the repo root and synced to PostHog via `make flag-sync`.

## Lifecycle

```
declare   →   sync   →   use   →   roll out   →   cleanup
flag-new      flag-sync   code      PostHog UI    delete
```

1. **Declare** — `make flag-new my-flag` adds an entry to `flags.yml`.
2. **Sync** — `make flag-sync` creates the flag in PostHog at 0% rollout.
3. **Use** — read the flag from code via the client wrapper (`src/lib/flags.js` or `app/lib/flags.py`).
4. **Roll out** — flip rollout % in the PostHog UI (yourself → beta → 100%).
5. **Cleanup** — once at 100% and stable, delete the flag check, the old code path, and the entry in `flags.yml` plus PostHog.

## Local development

You never need PostHog credentials to develop locally. Set an env var:

```bash
FLAG_INVOICE_TOTAL_V2=true npm run dev
```

The env var takes precedence over PostHog. If PostHog is unreachable and no env var is set, the wrapper falls back to `default_local` from `flags.yml`.

## Resolution order

When code calls `isFlagEnabled('key', distinctId, posthog)`:

1. **`FLAG_<UPPER_SNAKE_KEY>` env var** — for local dev and deterministic CI.
2. **PostHog runtime value** — the real source of truth in QA and prod.
3. **`default_local` from `flags.yml`** — fallback when PostHog is unreachable.

## When to use a flag

**Yes, flag it:**
- Anything you'd be nervous merging to `main` without a kill switch (payments, auth, data writes).
- Features that will sit on `main` for more than a day before going live.
- Behaviour changes you want to enable for beta users first.

**No, don't bother:**
- Bug fixes (you want everyone on the fix immediately).
- Pure refactors with no behaviour change.
- Small UI tweaks where rollback = revert + redeploy.

Over-flagging is a real cost. Each flag is a forked code path you have to maintain and eventually remove.

## Flagging updates (not just new features)

For new features, the flag wraps new code that didn't exist before. For updates, use **branch-by-abstraction**:

```js
function calculateTotal(invoice, user) {
  return isFlagEnabled('invoice-total-v2', user.id, posthog)
    ? calculateTotalV2(invoice)
    : calculateTotalLegacy(invoice);
}
```

Discipline: **the flag check lives at exactly one place** — the call site. Two implementations behind one switch. Don't sprinkle `if (flag)` throughout the new implementation.

## Schema reference (`flags.yml`)

```yaml
flags:
  - key: invoice-total-v2          # kebab-case; also FLAG_INVOICE_TOTAL_V2
    description: Switches invoice calculation to new rounding logic
    owner: chris@spinplates.io
    created: 2026-05-02
    issue: PLA-142                  # optional
    default_local: true             # fallback when env+PostHog both miss
    cleanup_by: 2026-08-01          # forcing function for audit (Phase 2)
```

## Environment variables

`make flag-sync` and `make flag-list` need:

- `POSTHOG_API_KEY` — personal API key from PostHog (Settings → Personal API keys)
- `POSTHOG_PROJECT_ID` — numeric project ID
- `POSTHOG_HOST` — optional, defaults to `https://us.posthog.com`

Place these in the consuming repo's `.env` (gitignored) and they'll be loaded automatically.
