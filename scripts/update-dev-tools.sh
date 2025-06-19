#!/bin/bash
set -e

echo "🔄 Updating dev-tools submodule..."

# Move to the submodule directory
cd "$(dirname "$0")/.."  # Moves to .dev-tools

# Pull latest from main
git checkout main
git pull origin main

# Return to parent project
cd ..

# Stage submodule update
git add .dev-tools

# Optional: auto-commit
read -p "✅ Staged .dev-tools update. Commit it now? [y/N]: " confirm
if [[ "$confirm" =~ ^[Yy]$ ]]; then
  git commit -m "chore: update dev-tools submodule"
  echo "✅ Committed dev-tools update."
else
  echo "ℹ️ You can now run: git commit -m 'chore: update dev-tools submodule'"
fi
