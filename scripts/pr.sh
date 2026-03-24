#!/bin/bash
set -e

BRANCH=$(git rev-parse --abbrev-ref HEAD)

if [ "$BRANCH" = "main" ]; then
  echo "Error: you are on main. Switch to your feature branch first."
  exit 1
fi

git push -u origin "$BRANCH"

EXISTING=$(gh pr list --head "$BRANCH" --base main --json number --jq '.[0].number' 2>/dev/null || echo "")

if [ -n "$EXISTING" ]; then
  echo "PR already exists:"
  gh pr view "$EXISTING" --json url --jq '.url'
else
  gh pr create --base main --fill
fi
