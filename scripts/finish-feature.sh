#!/bin/bash
set -e

if [ -z "$1" ]; then
  echo "Feature name required. Usage: make finish-feature name=your-feature"
  exit 1
fi

git checkout qa
git pull origin qa
git merge --no-ff feature/$1 -m "Merge feature/$1"
git push origin qa
echo "Merged feature/$1 into qa"
