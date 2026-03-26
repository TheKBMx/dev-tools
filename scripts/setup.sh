#!/bin/bash
set -e

# Copies workflow templates into the consuming repo's .github/workflows/.
# Run once when first adding dev-tools as a submodule.
# Usage: make setup

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEV_TOOLS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Resolve the consuming repo root (parent of the submodule)
REPO_ROOT=$(git -C "$DEV_TOOLS_DIR" rev-parse --show-superproject-working-tree 2>/dev/null || true)
if [ -z "$REPO_ROOT" ]; then
  # Running directly inside dev-tools (not as a submodule)
  REPO_ROOT=$(git -C "$DEV_TOOLS_DIR" rev-parse --show-toplevel)
fi

TEMPLATES_DIR="$DEV_TOOLS_DIR/workflow-templates"
WORKFLOWS_DIR="$REPO_ROOT/.github/workflows"

mkdir -p "$WORKFLOWS_DIR"

echo "Copying workflow templates to $WORKFLOWS_DIR..."
for f in "$TEMPLATES_DIR"/*.yml; do
  name=$(basename "$f")
  dest="$WORKFLOWS_DIR/$name"
  if [ -f "$dest" ]; then
    echo "  Skipping $name (already exists — delete it first to reset)"
  else
    cp "$f" "$dest"
    echo "  Copied $name"
  fi
done

echo ""
echo "Done. Review the files in .github/workflows/, then commit them:"
echo "  git add .github/workflows && git commit -m 'chore: add dev-tools workflow templates'"
