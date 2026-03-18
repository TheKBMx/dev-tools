#!/bin/bash
set -e

# Emergency use only. Run from your Linear hotfix branch.
# Bypasses the normal PR flow — use only for urgent production fixes.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "qa" ]; then
  echo "Error: release-hotfix must be run from your hotfix branch, not '$CURRENT_BRANCH'."
  echo "Switch to your Linear hotfix branch and try again."
  exit 1
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: you have uncommitted changes. Commit or stash them before releasing."
  exit 1
fi

HOTFIX_BRANCH="$CURRENT_BRANCH"
echo "Emergency hotfix release from branch: $HOTFIX_BRANCH"

git checkout main
git pull origin main
git merge --no-ff "$HOTFIX_BRANCH" -m "Merge $HOTFIX_BRANCH into main (emergency hotfix)"

git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
[ -z "$LATEST_TAG" ] && LATEST_TAG="v0.0.0"
VERSION_NUM="${LATEST_TAG#v}"
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUM"
PATCH=$((PATCH + 1))
VERSION="$MAJOR.$MINOR.$PATCH"

"$SCRIPT_DIR/apply-version.sh" "$VERSION"
git commit -m "chore: hotfix release v$VERSION"
git tag -a "v$VERSION" -m "Hotfix Release v$VERSION"
git push origin main "v$VERSION"

git checkout qa
git pull origin qa
git merge --no-ff main -m "Merge hotfix release v$VERSION from main into qa"
git push origin qa

echo "✅ Hotfix v$VERSION released from $HOTFIX_BRANCH."
echo "main and qa are now at v$VERSION."
