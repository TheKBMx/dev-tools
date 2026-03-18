#!/bin/bash
set -e

if ! command -v gh &> /dev/null; then
  echo "Error: the 'gh' CLI is required but not installed."
  echo "Install it from: https://cli.github.com/"
  echo "Then authenticate with: gh auth login"
  exit 1
fi

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "qa" ]; then
  echo "Error: pr-qa must be run from your feature branch, not '$CURRENT_BRANCH'."
  exit 1
fi

echo "Pushing $CURRENT_BRANCH to origin..."
git push origin "$CURRENT_BRANCH"

EXISTING_PR=$(gh pr list --head "$CURRENT_BRANCH" --base qa --json number --jq '.[0].number' 2>/dev/null || true)
if [ -n "$EXISTING_PR" ]; then
  echo "A PR already exists for $CURRENT_BRANCH -> qa (PR #$EXISTING_PR)."
  gh pr view "$CURRENT_BRANCH"
  exit 0
fi

echo "Opening PR: $CURRENT_BRANCH -> qa"
gh pr create --base qa --head "$CURRENT_BRANCH" --fill

echo "✅ PR created. Review and merge it in GitHub."
