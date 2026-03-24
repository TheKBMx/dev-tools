#!/bin/bash
set -e

if ! command -v gh &> /dev/null; then
  echo "Error: the 'gh' CLI is required but not installed."
  echo "Install it from: https://cli.github.com/"
  echo "Then authenticate with: gh auth login"
  exit 1
fi

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)

if [[ "$CURRENT_BRANCH" =~ ^release/v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  PR_HEAD="$CURRENT_BRANCH"
elif [ "$CURRENT_BRANCH" = "qa" ]; then
  PR_HEAD="qa"
else
  echo "Error: pr-main must be run from a release branch (release/vX.Y.Z) or the qa branch."
  echo "Currently on '$CURRENT_BRANCH'."
  echo "Run 'make prepare-release' first to create the release branch."
  exit 1
fi

echo "Pushing $PR_HEAD to origin..."
git push origin "$PR_HEAD"

VERSION=$(cat VERSION 2>/dev/null || echo "")
PR_TITLE="chore: release${VERSION:+ v$VERSION}"

EXISTING_PR=$(gh pr list --head "$PR_HEAD" --base main --json number --jq '.[0].number' 2>/dev/null || true)
if [ -n "$EXISTING_PR" ]; then
  echo "A PR already exists for $PR_HEAD -> main (PR #$EXISTING_PR)."
  gh pr view "$PR_HEAD"
  exit 0
fi

echo "Opening PR: $PR_HEAD -> main"
gh pr create --base main --head "$PR_HEAD" --title "$PR_TITLE" --fill

echo "✅ PR created. After merge, run: make tag-main"
