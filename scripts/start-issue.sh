#!/bin/bash
set -e

BRANCH="$1"

if [ -z "$BRANCH" ]; then
  echo "Error: Linear branch name required."
  echo "Usage: make start-issue pla-48-my-feature-name"
  exit 1
fi

git checkout main
git pull origin main
git checkout -b "$BRANCH"
git push -u origin HEAD

echo "✅ Created and tracking branch: $BRANCH"
echo ""
echo "Tip: if this change is risky to release, scaffold a feature flag with:"
echo "  make flag-new <kebab-case-key>"
