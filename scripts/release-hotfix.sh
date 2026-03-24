#!/bin/bash
set -e

# EMERGENCY USE ONLY.
# Merges your hotfix branch directly to main, bumps patch, tags, and deploys.
# Bypasses the normal PR + QA review flow.
# Use only for critical production fixes that cannot wait for a normal PR.

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)

if [ "$CURRENT_BRANCH" = "main" ]; then
  echo "Error: run release-hotfix from your hotfix branch, not main."
  exit 1
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: working tree is not clean. Commit or stash changes first."
  exit 1
fi

echo "WARNING: Emergency hotfix — merging '$CURRENT_BRANCH' directly to main without PR."
echo "Type 'yes' to continue:"
read -r CONFIRM
if [ "$CONFIRM" != "yes" ]; then
  echo "Aborted."
  exit 1
fi

HOTFIX_BRANCH="$CURRENT_BRANCH"

git checkout main
git pull origin main
git merge --no-ff "$HOTFIX_BRANCH" -m "hotfix: merge $HOTFIX_BRANCH into main"

# Bump patch from latest tag
git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1 || true)
if [ -z "$LATEST_TAG" ]; then
  LATEST_TAG="v0.0.0"
fi
VERSION_NUM="${LATEST_TAG#v}"
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUM"
PATCH=$((PATCH + 1))
NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}"
TAG="v${NEW_VERSION}"

# Build changelog entry
DATE=$(date +%Y-%m-%d)
LOG=$(git log "${LATEST_TAG}..HEAD" --oneline --no-merges | sed 's/^/- /' || true)
[ -z "$LOG" ] && LOG="- emergency hotfix"

echo "$NEW_VERSION" > VERSION

ENTRY="## [$NEW_VERSION] - $DATE (hotfix)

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

git add VERSION CHANGELOG.md
git commit -m "chore: hotfix release $TAG"
git tag -a "$TAG" -m "Hotfix release $TAG"
git push origin main
git push origin "$TAG"

echo "Hotfix $TAG released. Cloud Build prod trigger will fire automatically."
echo "QA will auto-deploy from the main push above."
