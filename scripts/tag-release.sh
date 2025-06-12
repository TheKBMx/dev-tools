#!/bin/bash
set -e

VERSION="$1"

if [ -z "$VERSION" ]; then
  echo "Usage: make tag-release 1.2.3"
  exit 1
fi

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
