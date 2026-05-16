#!/bin/bash
set -e

# Copies workflow templates and feature-flag scaffolding into the consuming
# repo. Run once when first adding dev-tools as a submodule.
#
# Usage:
#   make setup node      # Node / Next.js project
#   make setup python    # Python project
#
# Defaults to 'node' if no type is given (with a notice).

TYPE="${1:-}"

if [ -z "$TYPE" ]; then
  echo "Notice: no project type given, defaulting to 'node'."
  echo "        Use 'make setup python' if this is a Python service."
  TYPE="node"
fi

case "$TYPE" in
  node|python) ;;
  *)
    echo "Error: unknown project type '$TYPE'. Expected 'node' or 'python'."
    exit 1
    ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEV_TOOLS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Resolve the consuming repo root (parent of the submodule)
REPO_ROOT=$(git -C "$DEV_TOOLS_DIR" rev-parse --show-superproject-working-tree 2>/dev/null || true)
if [ -z "$REPO_ROOT" ]; then
  # Running directly inside dev-tools (not as a submodule)
  REPO_ROOT=$(git -C "$DEV_TOOLS_DIR" rev-parse --show-toplevel)
fi

WF_TEMPLATES_DIR="$DEV_TOOLS_DIR/workflow-templates"
WORKFLOWS_DIR="$REPO_ROOT/.github/workflows"
TEMPLATES_DIR="$DEV_TOOLS_DIR/templates"

mkdir -p "$WORKFLOWS_DIR"

echo "Copying workflow templates to $WORKFLOWS_DIR..."
for f in "$WF_TEMPLATES_DIR"/*.yml; do
  name=$(basename "$f")
  dest="$WORKFLOWS_DIR/$name"
  if [ -f "$dest" ]; then
    echo "  Skipping $name (already exists — delete it first to reset)"
  else
    cp "$f" "$dest"
    echo "  Copied $name"
  fi
done

# flags.yml at repo root
FLAGS_DEST="$REPO_ROOT/flags.yml"
if [ -f "$FLAGS_DEST" ]; then
  echo "Skipping flags.yml (already exists)"
else
  cp "$TEMPLATES_DIR/flags.yml.template" "$FLAGS_DEST"
  echo "Copied flags.yml"
fi

# Client wrapper, location depends on project type
if [ "$TYPE" = "node" ]; then
  CLIENT_DIR="$REPO_ROOT/src/lib"
  CLIENT_DEST="$CLIENT_DIR/flags.js"
  CLIENT_SRC="$TEMPLATES_DIR/flag-client.js.template"
else
  CLIENT_DIR="$REPO_ROOT/app/lib"
  CLIENT_DEST="$CLIENT_DIR/flags.py"
  CLIENT_SRC="$TEMPLATES_DIR/flag-client.py.template"
fi

mkdir -p "$CLIENT_DIR"
if [ -f "$CLIENT_DEST" ]; then
  echo "Skipping $(basename "$CLIENT_DEST") (already exists at $CLIENT_DEST)"
else
  cp "$CLIENT_SRC" "$CLIENT_DEST"
  echo "Copied $(basename "$CLIENT_DEST") to $CLIENT_DEST"
fi

echo ""
echo "Done. Review the new files, then commit them:"
echo "  git add .github/workflows flags.yml $(realpath --relative-to="$REPO_ROOT" "$CLIENT_DEST" 2>/dev/null || echo "$CLIENT_DEST")"
echo "  git commit -m 'chore: add dev-tools scaffolding'"
echo ""
if [ "$TYPE" = "node" ]; then
  echo "Don't forget: npm install js-yaml"
else
  echo "Don't forget: pip install pyyaml posthog"
fi
