#!/bin/bash
set -e

HOTFIX_NAME="$1"

if [ -z "$HOTFIX_NAME" ]; then
  echo "Usage: make finish-hotfix my-hotfix-name"
  exit 1
fi

git checkout main
git pull origin main
git merge --no-ff hotfix/$HOTFIX_NAME -m "Merge hotfix/$HOTFIX_NAME into main"
git push origin main

git checkout release/qa
git pull origin release/qa
git merge --no-ff hotfix/$HOTFIX_NAME -m "Merge hotfix/$HOTFIX_NAME into release/qa"
git push origin release/qa

echo "✅ Merged hotfix/$HOTFIX_NAME into main and release/qa"