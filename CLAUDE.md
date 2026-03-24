# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a shared Git workflow automation library designed to be consumed as a git submodule. It provides make targets and bash scripts that implement a GitHub Flow-based, Linear-integrated development workflow across multiple service repositories.

The model: `main` is always deployable. Merging to `main` auto-deploys to QA (via Cloud Build). Pushing a version tag deploys to production. There is no long-lived `qa` branch.

## Make Targets

```bash
make start-issue <linear-branch>  # Create branch from main using exact Linear branch name
make pr                           # Push current branch + open PR to main via gh CLI
make release [patch|minor|major]  # Bump version, update CHANGELOG, tag, push → triggers prod deploy
make release-hotfix               # EMERGENCY: merge current branch to main, tag, deploy (no PR)
make sync-main                    # Merge origin/main into current feature branch (no push)
make update-dev-tools             # Pull latest dev-tools submodule and optionally commit
make setup                        # Copy workflow templates to .github/workflows/ (run once on init)
```

No build, lint, or test pipeline — this is a shell scripting toolchain.

## Architecture

**Entry point:** `Makefile` — resolves `SCRIPT_DIR` using `$(lastword $(MAKEFILE_LIST))` and `realpath` so it works correctly when included from a consuming repo's Makefile via `include .dev-tools/Makefile`. The `%: @:` catch-all silently absorbs extra make goal arguments (e.g. `make release minor`).

**Branch model:**
- `main` — single protected branch; always deployable; merge to `main` triggers QA deploy; tag on `main` triggers prod deploy
- Linear issue branches (e.g. `pla-48-my-feature`) — branch from `main`, PR back to `main`; no `feature/` or `hotfix/` prefixes; exact Linear names preserve automatic issue linking
- No `qa` branch, no `release/` branches, no `develop` branch

**Deployment model:**
- QA: Cloud Build trigger on push to `main` branch
- Prod: Cloud Build trigger on tag matching `v*.*.*`
- Each consuming repo manages its own `cloudbuild.yaml`

**Script responsibilities:**
- `start-issue.sh` — checkout main, pull, create branch with exact Linear name, push with tracking
- `pr.sh` — push current branch, open PR to main via `gh` CLI; checks for existing PRs to avoid duplicates
- `release.sh` — validates on main, bumps semver, prepends CHANGELOG entry from `git log <last-tag>..HEAD`, commits, creates annotated tag, pushes commit + tag; tag push triggers Cloud Build prod deploy
- `release-hotfix.sh` — emergency bypass: merges current branch to main without PR, bumps patch, tags, pushes
- `sync-main.sh` — merges `origin/main` into current feature branch with `--no-ff`; no push
- `update-dev-tools.sh` — pulls latest in the submodule and prompts to commit
- `setup.sh` — copies `workflow-templates/*.yml` into the consuming repo's `.github/workflows/`

**Workflow templates** (in `workflow-templates/`, copied to consuming repos via `make setup`):
- `ci.yml` — stub CI workflow; triggers on PR to `main`; consuming repos add their own steps
- `release.yml` — `workflow_dispatch` with `patch/minor/major` input; runs `release.sh` via GitHub Actions; requires branch protection to allow `github-actions[bot]` to push to `main`, or use a PAT stored as `RELEASE_PAT`

**Versioning:** Semantic versioning (MAJOR.MINOR.PATCH). `release` accepts bump type as arg (default: patch). `release-hotfix` always bumps patch. Tags are pushed by `release.sh` or `release-hotfix.sh` — the tag is the prod deploy event.

## Integration Pattern

Consuming repos add this as a submodule at `.dev-tools/` and add `include .dev-tools/Makefile` to their own Makefile. Run `make setup` once to copy the workflow templates into `.github/workflows/`. Scripts are path-agnostic and make no assumptions about the consuming repo's structure.

When modifying scripts, preserve `set -e` at the top of each script and use `--no-ff` merges to maintain branch history.

## Cloud Build Setup (per consuming repo)

Two triggers required in GCP:

| Trigger name | Event | Filter | Deploys to |
|---|---|---|---|
| `deploy-qa` | Push to branch | `^main$` | QA environment |
| `deploy-prod` | Push new tag | `^v[0-9]+\.[0-9]+\.[0-9]+$` | Production |

Each repo provides its own `cloudbuild.yaml`.
