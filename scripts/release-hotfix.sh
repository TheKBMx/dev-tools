#!/bin/bash
set -e

HOTFIX_NAME="$1"
if [ -z "$HOTFIX_NAME" ]; then
  echo "Usage: make hotfix-release fix-name"
  exit 1
fi

# Checkout and update branches
git checkout main
git pull origin main
git merge --no-ff hotfix/$HOTFIX_NAME -m "Merge hotfix/$HOTFIX_NAME into main"

git checkout qa
git pull origin qa
git merge --no-ff hotfix/$HOTFIX_NAME -m "Merge hotfix/$HOTFIX_NAME into qa"

# Auto-increment PATCH version
git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
[ -z "$LATEST_TAG" ] && LATEST_TAG="v0.0.0"
VERSION_NUM=${LATEST_TAG#v}
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUM"
PATCH=$((PATCH + 1))
VERSION="$MAJOR.$MINOR.$PATCH"

# Update VERSION file
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/apply-version.sh" "$VERSION"

# Commit, tag, push
git commit -m "chore: hotfix release v$VERSION"
git tag -a "v$VERSION" -m "Hotfix Release v$VERSION"
git push origin main qa "v$VERSION"

echo "✅ Hotfix v$VERSION released from hotfix/$HOTFIX_NAME"
