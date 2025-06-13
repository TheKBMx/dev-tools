#!/bin/bash
set -e

FEATURE="$1"

if [ -z "$FEATURE" ]; then
  echo "Feature name required. Usage: make finish-feature your-feature"
  exit 1
fi

git checkout qa
git pull origin qa
git merge --no-ff feature/$FEATURE -m "Merge feature/$FEATURE"
git push origin qa

echo "✅ Merged feature/$FEATURE into qa"
