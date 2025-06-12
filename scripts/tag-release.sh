#!/bin/bash
set -e

VERSION="$1"

if [ -z "$VERSION" ]; then
  echo "Usage: make tag-release 1.2.3"
  exit 1
fi

# Checkout main and update
git checkout main
git pull origin main

# Write to VERSION file
echo "$VERSION" > VERSION
git add VERSION
git commit -m "chore: bump version to $VERSION"

# Tag and push
git tag -a "v$VERSION" -m "Release v$VERSION"
git push origin main
git push origin "v$VERSION"

echo "✅ Tagged and pushed release v$VERSION, VERSION file updated"
