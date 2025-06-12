#!/bin/bash
set -e

if [ -z "$1" ]; then
  echo "Version required. Usage: make tag-release version=1.2.3"
  exit 1
fi

git checkout main
git pull origin main
git tag -a v$1 -m "Release v$1"
git push origin v$1
echo "Tagged release v$1"
