#!/bin/bash
set -e

# Usage: release.sh [patch|minor|major]
# Bumps VERSION, updates CHANGELOG, commits, tags, and pushes.
# The tag push triggers your Cloud Build prod deployment.

BUMP="${1:-patch}"

case "$BUMP" in
  patch|minor|major) ;;
  *)
    echo "Error: bump must be patch, minor, or major (got '$BUMP')"
    exit 1
    ;;
esac

# Must be on main
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ]; then
  echo "Error: releases must be cut from main (currently on '$CURRENT_BRANCH')"
  echo "Merge your work via PR first, then run: make release $BUMP"
  exit 1
fi

# Must be clean
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: working tree is not clean. Commit or stash changes first."
  exit 1
fi

git pull origin main

# Read and bump version
if [ ! -f VERSION ]; then
  echo "0.0.0" > VERSION
fi
CURRENT_VERSION=$(cat VERSION | tr -d '[:space:]')
IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VERSION"

case "$BUMP" in
  major) MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
  minor) MINOR=$((MINOR + 1)); PATCH=0 ;;
  patch) PATCH=$((PATCH + 1)) ;;
esac

NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}"
TAG="v${NEW_VERSION}"

echo "Releasing $TAG ($BUMP bump from $CURRENT_VERSION)..."

# Determine range for changelog
git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1 || true)

# Build changelog entry
DATE=$(date +%Y-%m-%d)
if [ -n "$LATEST_TAG" ]; then
  LOG=$(git log "${LATEST_TAG}..HEAD" --oneline --no-merges | sed 's/^/- /' || true)
else
  LOG=$(git log --oneline --no-merges | sed 's/^/- /' || true)
fi

[ -z "$LOG" ] && LOG="- no changes recorded"

# Write VERSION
echo "$NEW_VERSION" > VERSION

# Prepend to CHANGELOG.md
ENTRY="## [$NEW_VERSION] - $DATE

$LOG
"
if [ -f CHANGELOG.md ]; then
  TEMP=$(mktemp)
  printf '%s\n\n' "$ENTRY" > "$TEMP"
  cat CHANGELOG.md >> "$TEMP"
  mv "$TEMP" CHANGELOG.md
else
  printf '%s\n' "$ENTRY" > CHANGELOG.md
fi

# Commit, tag, push
git add VERSION CHANGELOG.md
git commit -m "chore: release $TAG"
git tag -a "$TAG" -m "Release $TAG"
git push origin main
git push origin "$TAG"

echo "Released $TAG — Cloud Build prod trigger will fire automatically."
