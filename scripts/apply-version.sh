#!/bin/bash
set -e

VERSION="$1"

if [ -z "$VERSION" ]; then
  echo "Usage: apply-version.sh 1.2.3"
  exit 1
fi

echo "📦 Applying version $VERSION..."

# Update VERSION file
echo "$VERSION" > VERSION
git add VERSION

# Prepend to CHANGELOG.md
touch CHANGELOG.md
LATEST_TAG=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
TEMP_CHANGELOG=$(mktemp)

echo "## v$VERSION - $(date +%Y-%m-%d)" > "$TEMP_CHANGELOG"
echo "" >> "$TEMP_CHANGELOG"
git log "$LATEST_TAG"..HEAD --pretty=format:"- %s (%an)" >> "$TEMP_CHANGELOG"
printf "\n\n" >> "$TEMP_CHANGELOG"
cat CHANGELOG.md >> "$TEMP_CHANGELOG"
mv "$TEMP_CHANGELOG" CHANGELOG.md

git add CHANGELOG.md

echo "✅ VERSION and CHANGELOG.md updated for v$VERSION"
