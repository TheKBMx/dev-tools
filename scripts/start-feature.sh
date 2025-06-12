#!/bin/bash
set -e

if [ -z "$1" ]; then
  echo "Feature name required. Usage: make start-feature name=your-feature"
  exit 1
fi

git checkout main
git pull origin main
git checkout -b feature/$1
echo "Created and switched to feature/$1"
