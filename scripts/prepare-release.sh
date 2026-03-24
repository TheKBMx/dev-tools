#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

BUMP_TYPE="${1:-patch}"
BUMP_TYPE=$(echo "$BUMP_TYPE" | tr '[:upper:]' '[:lower:]')

case "$BUMP_TYPE" in
  patch|minor|major) ;;
  *)
    echo "Error: invalid bump type '$BUMP_TYPE'. Use patch, minor, or major."
    exit 1
    ;;
esac

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "qa" ]; then
  echo "Error: prepare-release must be run on the qa branch. Currently on '$CURRENT_BRANCH'."
  exit 1
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: you have uncommitted changes. Commit or stash them before running prepare-release."
  exit 1
fi

if git ls-remote --exit-code --heads origin qa &>/dev/null; then
  git pull origin qa
fi

git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
[ -z "$LATEST_TAG" ] && LATEST_TAG="v0.0.0"
VERSION_NUM="${LATEST_TAG#v}"
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUM"

case "$BUMP_TYPE" in
  major) MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
  minor) MINOR=$((MINOR + 1)); PATCH=0 ;;
  patch) PATCH=$((PATCH + 1)) ;;
esac

VERSION="$MAJOR.$MINOR.$PATCH"
RELEASE_BRANCH="release/v$VERSION"

CURRENT_VERSION=$(cat VERSION 2>/dev/null || echo "0.0.0")
if [ "$CURRENT_VERSION" = "$VERSION" ]; then
  echo "Error: VERSION already contains $VERSION. This release may have already been prepared."
  echo "If you need to re-prepare, first revert VERSION and CHANGELOG.md."
  exit 1
fi

COMMIT_COUNT=$(git log "${LATEST_TAG}..HEAD" --oneline 2>/dev/null | wc -l | tr -d ' ')
if [ "$COMMIT_COUNT" -eq 0 ]; then
  echo "Error: no commits since $LATEST_TAG. Nothing to release."
  exit 1
fi

if git show-ref --verify --quiet "refs/heads/$RELEASE_BRANCH" || git ls-remote --exit-code --heads origin "$RELEASE_BRANCH" &>/dev/null; then
  echo "Error: branch '$RELEASE_BRANCH' already exists. Delete it before re-preparing."
  exit 1
fi

echo "Preparing release v$VERSION ($BUMP_TYPE bump from $LATEST_TAG)..."
echo "Creating release branch: $RELEASE_BRANCH"

git checkout -b "$RELEASE_BRANCH"

"$SCRIPT_DIR/apply-version.sh" "$VERSION"

git commit -m "chore: prepare release v$VERSION"
git push origin "$RELEASE_BRANCH"

echo "✅ Release branch '$RELEASE_BRANCH' is ready at v$VERSION."
echo "   qa was not modified — no QA redeployment triggered."
echo ""
echo "Next step: open the release PR"
echo "  make pr-main"
