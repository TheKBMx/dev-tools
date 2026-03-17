#!/bin/bash
set -e

# Transitional script: manually tag main after a release PR merges.
# Replace with GitHub Actions auto-tagging once CI is configured.

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ]; then
  echo "Error: tag-main must be run from the main branch. Currently on '$CURRENT_BRANCH'."
  echo "Run: git checkout main && git pull origin main"
  exit 1
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: you have uncommitted changes."
  exit 1
fi

git pull origin main

VERSION=$(cat VERSION 2>/dev/null || echo "")
if [ -z "$VERSION" ]; then
  echo "Error: VERSION file is empty or missing."
  exit 1
fi

TAG="v$VERSION"

git fetch --tags --force
if git tag --list "$TAG" | grep -q "$TAG"; then
  echo "Error: tag $TAG already exists. Was this release already tagged?"
  exit 1
fi

git tag -a "$TAG" -m "Release $TAG"
git push origin "$TAG"

echo "✅ Tagged and pushed $TAG."
echo "Cloud Build will now trigger the production deploy."
