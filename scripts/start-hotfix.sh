#!/bin/bash
set -e

HOTFIX_NAME="$1"

if [ -z "$HOTFIX_NAME" ]; then
  echo "Usage: make start-hotfix my-hotfix-name"
  exit 1
fi

git checkout main
git pull origin main
git checkout -b hotfix/$HOTFIX_NAME

echo "✅ Created and switched to hotfix/$HOTFIX_NAME"