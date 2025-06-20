#!/bin/bash
set -e

# Checkout main
git checkout main
git pull origin main

# Prompt for release type using select menu
PS3="Select release type: "
select RELEASE_TYPE in MAJOR MINOR PATCH; do
  if [[ -n "$RELEASE_TYPE" ]]; then
    break
  else
    echo "Invalid selection. Please choose 1, 2, or 3."
  fi
done
RELEASE_TYPE=$(echo "$RELEASE_TYPE" | tr '[:lower:]' '[:upper:]')

# Get latest tag
git fetch --tags --force
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
if [ -z "$LATEST_TAG" ]; then
  LATEST_TAG="v0.0.0"
fi

# Parse version numbers
VERSION_NUM=${LATEST_TAG#v}
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUM"

# Increment version
case "$RELEASE_TYPE" in
  MAJOR)
    MAJOR=$((MAJOR + 1))
    MINOR=0
    PATCH=0
    ;;
  MINOR)
    MINOR=$((MINOR + 1))
    PATCH=0
    ;;
  PATCH)
    PATCH=$((PATCH + 1))
    ;;
  *)
    echo "Invalid release type. Use MAJOR, MINOR, or PATCH."
    exit 1
    ;;
esac

VERSION="$MAJOR.$MINOR.$PATCH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$SCRIPT_DIR/apply-version.sh" "$VERSION"

# Tag and push
git commit -m "chore: release v$VERSION"
git tag -a "v$VERSION" -m "Release v$VERSION"
git push origin main "v$VERSION"

echo "✅ Tagged v$VERSION, updated VERSION and CHANGELOG.md"
