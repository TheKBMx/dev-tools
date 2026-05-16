# dev-tools

Shared developer tooling used across multiple services. Provides Git automation scripts and a common Makefile that standardise a Linear-integrated, GitHub Flow development workflow.

## How It Works

`main` is the only long-lived branch and is always deployable.

- **Merging to `main`** → auto-deploys to QA (Cloud Build trigger on branch push)
- **Pushing a version tag** → deploys to production (Cloud Build trigger on tag push)

There is no `qa` branch, no `release/` branches.

## Prerequisites

- **Git**
- **`gh` CLI** — required for `make pr`. Install from [cli.github.com](https://cli.github.com/) and authenticate with `gh auth login`.

## Make Targets

### `make start-issue <linear-branch-name>`

Creates a branch from `main` using the exact Linear-generated name (e.g. `pla-48-build-airflow-dag`). Uses the exact name to keep automatic Linear issue linking working.

```bash
make start-issue pla-48-build-airflow-dag
```

### `make pr`

Pushes your current branch and opens a PR to `main` via the `gh` CLI. Checks for an existing PR first to avoid duplicates.

### `make release [patch|minor|major]`

Cuts a release from `main`. Defaults to `patch`.

- Validates you are on `main` with a clean working tree
- Bumps the semantic version in `VERSION`
- Prepends an entry to `CHANGELOG.md` from commits since the last tag
- Commits `chore: release vX.Y.Z`, creates an annotated tag, pushes both
- The tag push triggers Cloud Build to deploy to production

```bash
make release            # patch bump (default)
make release minor
make release major
```

You can also trigger a release without touching the command line via **GitHub Actions → Release → Run workflow** and selecting the bump type from the dropdown.

### `make sync-main`

Merges `main` into your current feature branch. Does not push — review the result before pushing.

### `make release-hotfix`

**Emergency use only.** Run from your hotfix branch. Merges directly to `main`, bumps the patch version, tags, and pushes — bypassing the normal PR and QA review flow.

### `make update-dev-tools`

Updates the dev-tools submodule to latest `main` and optionally commits the update.

### `make setup <node|python>`

Copies workflow templates into `.github/workflows/` and feature-flag scaffolding (`flags.yml`, client wrapper) into the repo. Run once when first adding dev-tools as a submodule. Pass `node` for Node/Next.js projects, `python` for Python services.

### `make flag-new <kebab-case-key>`

Scaffolds a new feature flag entry in `flags.yml`. Fills in owner, date, and the current Linear issue (detected from branch name) automatically. See [docs/feature-flags.md](docs/feature-flags.md).

### `make flag-sync`

Syncs declared flags in `flags.yml` to PostHog (creates missing flags at 0% rollout, leaves existing flags untouched). Requires `POSTHOG_API_KEY` and `POSTHOG_PROJECT_ID` in env or `.env`.

### `make flag-list`

Shows local `flags.yml` entries alongside their current PostHog state, so you can spot drift.

---

## Typical Workflows

### Feature Development

```bash
make start-issue pla-48-my-feature   # branch from main
# ... work, commit, push ...
make sync-main                        # pull in latest main if needed
make pr                               # open PR to main
# PR reviewed + merged → QA auto-deploys
```

### Releasing to Production

Once you've reviewed QA, cut a release from `main`:

```bash
# Option A: command line
make release                         # or: make release minor / major

# Option B: GitHub UI
# Actions → Release → Run workflow → choose bump type → Run
```

The tag push triggers Cloud Build to deploy to production.

### Emergency Hotfix

```bash
make start-issue pla-91-fix-prod-login   # branch from main
# ... fix and commit ...
make release-hotfix                       # merge to main, tag, deploy
```

### Releasing One of Multiple Merged Features

When two features are both on `main` but you only want to promote one to production, you have two options.

**Option 1 — Don't merge the second feature yet (preferred)**

Hold the second PR as approved-but-not-merged until the first feature is released. Merge sequentially, release sequentially.

```
Feature X merges → QA looks good → make release → prod
Feature Y merges → QA → make release → prod
```

This is the right default. Small, frequent releases mean features don't queue for long.

**Option 2 — Revert Y, release X, re-apply Y**

If both features have already merged and you need to hold one back:

```bash
# 1. Revert Y from main
git revert <Y-merge-sha>        # creates a clean revert commit
git push origin main            # QA now reflects X only

# 2. Release X to prod
make release

# 3. When Y is ready, undo the revert
git revert <revert-commit-sha>  # re-applies Y
git push origin main
make release
```

This works cleanest with **squash merges** — each PR is a single commit, so the revert is surgical. Note that the prod deploy for X will be from a state that QA didn't test explicitly (Y is absent), so a quick smoke test is worthwhile before tagging.

---

## Integration Instructions

### Adding to a new repo

1. Add as a submodule:

   ```bash
   git submodule add https://github.com/TheKBMx/dev-tools.git .dev-tools
   ```

2. Include the shared Makefile in your project Makefile:

   ```makefile
   include .dev-tools/Makefile
   ```

3. Copy the workflow templates and flag scaffolding:

   ```bash
   make setup node      # or: make setup python
   git add .github/workflows flags.yml src/lib/flags.js  # adjust path for python
   git commit -m "chore: add dev-tools scaffolding"
   ```

4. Open `.github/workflows/ci.yml` and add your project-specific CI steps.

5. Set up two Cloud Build triggers in GCP:

   | Trigger | Event | Filter | Deploys to |
   |---|---|---|---|
   | `deploy-qa` | Push to branch | `^main$` | QA |
   | `deploy-prod` | Push new tag | `^v[0-9]+\.[0-9]+\.[0-9]+$` | Production |

6. *(Optional)* To allow the Release GitHub Action to push to `main` without a PAT, go to **Settings → Branches → main protection rule** and add `github-actions[bot]` to the bypass list. Alternatively, store a PAT as `RELEASE_PAT` and update the `release.yml` workflow to use it.

### Cloning a repo that uses dev-tools

```bash
git clone --recurse-submodules https://github.com/TheKBMx/your-repo.git
```

If you already have the repo locally:

```bash
git submodule update --init --recursive
```

### Keeping dev-tools up to date

```bash
make update-dev-tools
```

---

## Notes

- All scripts live in `./scripts/` and are marked executable.
- Do not modify this repo per-project — contribute improvements here so all teams benefit.
- Consuming repos should pin to a specific commit or tag for stability.

## Contributing

Open a PR with a clear purpose. Changes must be reusable across all consuming services and make no assumptions about the host repo's structure.
