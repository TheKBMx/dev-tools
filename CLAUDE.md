# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a shared Git workflow automation library designed to be consumed as a git submodule. It provides make targets and bash scripts that standardize a Linear-integrated, PR-first development workflow across multiple service repositories.

## Make Targets

```bash
make start-issue <linear-branch>  # Create branch from main using exact Linear branch name
make prepare-release [patch|minor|major]  # On qa: bump version, update CHANGELOG, create release/vX.Y.Z branch, push it
make pr-qa                        # Push current branch + open PR to qa via gh CLI
make pr-main                      # Push release/vX.Y.Z (or qa) + open release PR to main via gh CLI
make tag-main                     # Tag main from VERSION file, push tag (triggers Cloud Build)
make sync-qa                      # Merge main into qa + push (post-hotfix sync)
make sync-main                    # Merge main into current branch (no push)
make release-hotfix               # EMERGENCY: merge current branch to main, tag, sync qa
make update-dev-tools             # Pull latest dev-tools submodule and optionally commit
```

No build, lint, or test pipeline — this is a shell scripting toolchain.

## Architecture

**Entry point:** `Makefile` — resolves `SCRIPT_DIR` using `$(lastword $(MAKEFILE_LIST))` and `realpath` so it works correctly when included from a consuming repo's Makefile via `include .dev-tools/Makefile`. The `%: @:` catch-all silently absorbs extra make goal arguments (e.g. `make prepare-release minor`).

**Branch model:**
- `main` — production; tagged by `make tag-main` after release PR merges (or auto-tagged by GitHub Actions once configured)
- `qa` — staging; features merge here via PR before release; **only feature PR merges trigger QA deployment** — tooling never pushes directly to `qa`
- `release/vX.Y.Z` — short-lived release prep branch created from `qa` by `make prepare-release`; merged to `main` via PR, then deleted; version bump lives here, not on `qa`
- Linear issue branches (e.g. `pla-48-my-feature`) — no `feature/` or `hotfix/` prefixes; exact Linear names preserve automatic issue linking

**Script responsibilities:**
- `start-issue.sh` — checkout main, pull, create branch with exact Linear name, push with tracking
- `prepare-release.sh` — validates on qa, bumps semver, creates `release/vX.Y.Z` branch from qa, calls `apply-version.sh`, commits and pushes the release branch (qa is never pushed to)
- `pr-qa.sh` / `pr-main.sh` — push branch + open PR via `gh` CLI; check for existing PRs to avoid duplicates; `pr-main.sh` accepts either a `release/vX.Y.Z` branch or `qa` as the PR source
- `sync-qa.sh` — merges main into qa with `--no-ff`, pushes; used post-hotfix to keep qa in sync
- `sync-main.sh` — merges `origin/main` into current feature branch; no push
- `tag-main.sh` — reads `VERSION`, creates annotated tag, pushes; transitional until GHA auto-tagging
- `release-hotfix.sh` — emergency bypass: merges current branch to main, bumps patch, tags, syncs qa
- `apply-version.sh` — internal utility: writes `VERSION` file, prepends `CHANGELOG.md` entry from `git log $LATEST_TAG..HEAD`, stages both; called by `prepare-release.sh` and `release-hotfix.sh`
- `update-dev-tools.sh` — pulls latest in the submodule and prompts to commit

**Versioning:** Semantic versioning (MAJOR.MINOR.PATCH). `prepare-release` accepts bump type as arg (default: patch). `release-hotfix` always bumps patch. Tags are created by `tag-main` (normal flow) or directly by `release-hotfix` (emergency).

## Integration Pattern

Consuming repos add this as a submodule at `.dev-tools/` and add `include .dev-tools/Makefile` to their own Makefile. Scripts must remain path-agnostic and make no assumptions about the consuming repo's structure.

When modifying scripts, preserve `set -e` at the top of each script and use `--no-ff` merges to maintain branch history.
