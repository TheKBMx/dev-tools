#!/bin/bash
set -e

HOTFIX_NAME="$1"
if [ -z "$HOTFIX_NAME" ]; then
  echo "Usage: make hotfix-release fix-name"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Step 1: Merge hotfix into main
git checkout main
git pull origin main
git merge --no-ff hotfix/$HOTFIX_NAME -m "Merge hotfix/$HOTFIX_NAME into main"

# Step 2: Bump patch version on main
git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
[ -z "$LATEST_TAG" ] && LATEST_TAG="v0.0.0"
VERSION_NUM=${LATEST_TAG#v}
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUM"
PATCH=$((PATCH + 1))
VERSION="$MAJOR.$MINOR.$PATCH"

# Step 3: Apply version and changelog on main
"$SCRIPT_DIR/apply-version.sh" "$VERSION"
git commit -m "chore: hotfix release v$VERSION"
git tag -a "v$VERSION" -m "Hotfix Release v$VERSION"
git push origin main "v$VERSION"

# Step 4: Merge updated main into qa
git checkout qa
git pull origin qa
git merge --no-ff main -m "Merge hotfix release v$VERSION from main"
git push origin qa

echo "✅ Hotfix v$VERSION released from hotfix/$HOTFIX_NAME"
