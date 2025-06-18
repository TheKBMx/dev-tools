#!/bin/bash
set -e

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

# Checkout main
git checkout main
git pull origin main

# Write version
echo "$VERSION" > VERSION
git add VERSION

# Generate changelog
TEMP_CHANGELOG=$(mktemp)
echo "## v$VERSION - $(date +%Y-%m-%d)" > "$TEMP_CHANGELOG"
echo "" >> "$TEMP_CHANGELOG"
git log $(git describe --tags --abbrev=0 2>/dev/null || echo "")..HEAD --pretty=format:"- %s (%an)" >> "$TEMP_CHANGELOG"
echo "" >> "$TEMP_CHANGELOG"
echo "" >> "$TEMP_CHANGELOG"
cat CHANGELOG.md >> "$TEMP_CHANGELOG"
mv "$TEMP_CHANGELOG" CHANGELOG.md

git add CHANGELOG.md
git commit -m "chore: release v$VERSION"

# Tag and push
git tag -a "v$VERSION" -m "Release v$VERSION"
git push origin main
git push origin "v$VERSION"

echo "✅ Tagged v$VERSION, updated VERSION and CHANGELOG.md"
