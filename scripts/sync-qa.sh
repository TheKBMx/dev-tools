#!/bin/bash
set -e

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Error: you have uncommitted changes. Commit or stash them first."
  exit 1
fi

git checkout main
git pull origin main

git checkout qa
git pull origin qa
git merge --no-ff main -m "chore: sync qa from main"
git push origin qa

echo "✅ qa is now synced with main."
