#!/bin/bash
set -e

if ! command -v gh &> /dev/null; then
  echo "Error: the 'gh' CLI is required but not installed."
  echo "Install it from: https://cli.github.com/"
  echo "Then authenticate with: gh auth login"
  exit 1
fi

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "qa" ]; then
  echo "Error: pr-main must be run from the qa branch. Currently on '$CURRENT_BRANCH'."
  echo "Run 'make prepare-release' first to prepare qa for release."
  exit 1
fi

echo "Pushing qa to origin..."
git push origin qa

VERSION=$(cat VERSION 2>/dev/null || echo "")
PR_TITLE="chore: release${VERSION:+ v$VERSION}"

EXISTING_PR=$(gh pr list --head qa --base main --json number --jq '.[0].number' 2>/dev/null || true)
if [ -n "$EXISTING_PR" ]; then
  echo "A PR already exists for qa -> main (PR #$EXISTING_PR)."
  gh pr view qa
  exit 0
fi

echo "Opening PR: qa -> main"
gh pr create --base main --head qa --title "$PR_TITLE" --fill

echo "✅ PR created. After merge, run: make tag-main"
