#!/bin/bash
set -e

FEATURE="$1"

if [ -z "$FEATURE" ]; then
  echo "Feature name required. Usage: make start-feature your-feature"
  exit 1
fi

git checkout main
git pull origin main
git checkout -b feature/$FEATURE

echo "✅  Created and switched to feature/$FEATURE"
