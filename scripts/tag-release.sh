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
echo "## v$VERSION - $(date +%Y-%m-%d)" >> CHANGELOG.md
git log $(git describe --tags --abbrev=0 2>/dev/null || echo "")..HEAD --pretty=format:"- %s (%an)" >> CHANGELOG.md
echo "" >> CHANGELOG.md

git add CHANGELOG.md
git commit -m "chore: release v$VERSION"

# Tag and push
git tag -a "v$VERSION" -m "Release v$VERSION"
git push origin main
git push origin "v$VERSION"

echo "✅ Tagged v$VERSION, updated VERSION and CHANGELOG.md"
