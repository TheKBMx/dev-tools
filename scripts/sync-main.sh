#!/bin/bash
set -e

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "qa" ]; then
  echo "Error: sync-main is for feature branches. You are on '$CURRENT_BRANCH'."
  exit 1
fi

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: you have uncommitted changes. Commit or stash them first."
  exit 1
fi

git fetch origin main
git merge --no-ff origin/main -m "chore: sync $CURRENT_BRANCH with main"

echo "✅ Merged main into $CURRENT_BRANCH."
echo "Review the result, then: git push"
