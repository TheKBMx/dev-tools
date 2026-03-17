# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a shared Git workflow automation library designed to be consumed as a git submodule. It provides make targets and bash scripts that standardize a Git Flow-like branching strategy across multiple service repositories.

## Make Targets

```bash
make start-feature <name>     # Create feature/<name> from main
make finish-feature <name>    # Merge feature/<name> into qa
make start-hotfix <name>      # Create hotfix/<name> from main
make release-hotfix <name>    # Merge hotfix to main & qa, bump patch version, tag
make release                  # Merge qa→main, prompt for version bump, tag, push
make tag-release              # Version bump, tag, and push (no qa merge)
make update-dev-tools         # Pull latest dev-tools submodule and optionally commit
```

No build, lint, or test pipeline — this is a shell scripting toolchain.

## Architecture

**Entry point:** `Makefile` — resolves `SCRIPT_DIR` using `$(lastword $(MAKEFILE_LIST))` and `realpath` so it works correctly when included from a consuming repo's Makefile via `include .dev-tools/Makefile`.

**Branch model:**
- `main` — production, always tagged with semantic versions
- `qa` — staging, features merge here before release
- `feature/*` and `hotfix/*` — temporary branches

**Script responsibilities:**
- `start-feature.sh` / `finish-feature.sh` — feature branch lifecycle
- `start-hotfix.sh` / `release-hotfix.sh` — hotfix branch lifecycle; after tagging on main, merges updated main back into qa to keep branches in sync
- `release.sh` — merges qa→main then calls `apply-version.sh`
- `tag-release.sh` — tags current main without a qa merge
- `apply-version.sh` — updates `VERSION` file, prepends a changelog entry to `CHANGELOG.md` using `git log $LATEST_TAG..HEAD`, stages both files
- `update-dev-tools.sh` — pulls latest in the submodule and prompts to commit

**Versioning:** Semantic versioning (MAJOR.MINOR.PATCH). `release.sh` and `release-hotfix.sh` interactively prompt for the increment type, fetch existing tags to derive the current version, then delegate to `apply-version.sh`.

## Integration Pattern

Consuming repos add this as a submodule at `.dev-tools/` and add `include .dev-tools/Makefile` to their own Makefile. Scripts must remain path-agnostic and make no assumptions about the consuming repo's structure.

When modifying scripts, preserve `set -e` at the top of each script and use `--no-ff` merges to maintain branch history.
