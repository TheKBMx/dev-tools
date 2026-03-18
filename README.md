# 🛠️ dev-tools

Shared developer tooling used across multiple services. Provides Git automation scripts and a common Makefile that standardizes the Linear-integrated, PR-first development workflow.

## Prerequisites

- **Git**
- **`gh` CLI** — required for `make pr-qa` and `make pr-main`. Install from [cli.github.com](https://cli.github.com/) and authenticate with `gh auth login`.

## Make Targets

### `make start-issue <linear-branch-name>`

Creates a branch using the exact Linear-generated name (e.g. `pla-48-build-airflow-dag`), checking out and pulling `main` first, then pushing with tracking. Use the branch name exactly as Linear shows it to keep automatic issue linking working.

```bash
make start-issue pla-48-build-airflow-dag
```

### `make pr-qa`

Pushes your current branch and opens a PR targeting `qa` via the `gh` CLI. Run this when your feature is ready for QA review. Must not be run from `main` or `qa`.

### `make prepare-release [patch|minor|major]`

Run from the `qa` branch when qa is ready for production. Defaults to a `patch` bump.

- Validates you are on `qa` with a clean working tree
- Computes the next semantic version
- Updates `VERSION` and prepends an entry to `CHANGELOG.md`
- Commits `chore: prepare release vX.Y.Z` and pushes `qa`

```bash
make prepare-release          # patch bump (default)
make prepare-release minor    # minor bump
make prepare-release major    # major bump
```

### `make pr-main`

Pushes `qa` and opens a PR from `qa` to `main` via the `gh` CLI. Run this after `make prepare-release`.

### `make tag-main`

Switches to `main`, pulls, reads the `VERSION` file, creates an annotated git tag `vX.Y.Z`, and pushes it. Run this after the release PR is merged to main. This triggers your Cloud Build deploy pipeline. Can be run from any branch.

> Once GitHub Actions auto-tagging is configured, this becomes an optional fallback.

### `make sync-qa`

Merges `main` into `qa` and pushes. Use this after a hotfix PR is merged to `main` via the normal PR flow, to keep `qa` in sync.

### `make sync-main`

Merges `main` into your current feature branch. Does not push — review the merge result before pushing. Use this to keep your branch up to date with production.

### `make release-hotfix`

**Emergency use only.** Run from your Linear hotfix branch. Directly merges the current branch into `main`, bumps the patch version, tags, pushes `main`, then merges `main` back into `qa` and pushes `qa`. Bypasses the normal PR flow.

### `make update-dev-tools`

Updates the dev-tools submodule to the latest `main` and optionally commits the update.

---

## Typical Workflows

### Feature Development

```bash
make start-issue pla-48-my-feature   # create branch from main
# ... do your work, commit, push ...
make sync-main                        # pull in latest main if needed
make pr-qa                            # open PR to qa for review
# merge PR in GitHub
```

### Release to Production

```bash
git checkout qa && git pull origin qa
make prepare-release                  # bump version, update changelog
make pr-main                          # open release PR qa → main
# get PR reviewed and merged in GitHub
make tag-main                         # tag the release → triggers Cloud Build
```

### Emergency Hotfix

```bash
make start-issue pla-91-fix-prod-login   # branch from main
# ... fix and commit ...
make release-hotfix                       # merge to main, tag, sync qa
```

### After a Hotfix PR Merges to Main (Non-Emergency)

```bash
make sync-qa    # pull the hotfix into qa
```

---

## Integration Instructions

In each service repo:

1. Add this repo as a submodule:

   ```bash
   git submodule add https://github.com/TheKBMx/dev-tools.git .dev-tools
   ```

2. Include the shared Makefile in your project Makefile:

   ```makefile
   include .dev-tools/Makefile
   ```

3. To update the shared tools:

   ```bash
   make update-dev-tools
   ```

## Cloning a Repository with the Submodule

```bash
git clone --recurse-submodules https://github.com/TheKBMx/your-repo.git
```

If you already have the repo locally and the submodule was just added:

```bash
git checkout main && git pull origin main
git submodule update --init --recursive
```

---

## Notes

- All scripts live in `./scripts/` and are marked as executable.
- Do not modify this repo per project — contribute improvements here for all teams.
- Each consuming project should pin to a specific commit or tag for stability.

## Contributing

Open a PR with a clear purpose, reusable across services, and minimal assumptions about the host repo.
