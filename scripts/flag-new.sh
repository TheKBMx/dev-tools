#!/bin/bash
set -e

# Appends a new flag entry to the consuming repo's flags.yml with sensible defaults.
# Usage: make flag-new <kebab-case-key>

KEY="$1"

if [ -z "$KEY" ]; then
  echo "Error: flag key required."
  echo "Usage: make flag-new my-new-flag"
  exit 1
fi

if ! echo "$KEY" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$'; then
  echo "Error: key must be kebab-case (lowercase letters, digits, hyphens). Got: $KEY"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEV_TOOLS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

REPO_ROOT=$(git -C "$DEV_TOOLS_DIR" rev-parse --show-superproject-working-tree 2>/dev/null || true)
if [ -z "$REPO_ROOT" ]; then
  REPO_ROOT=$(git -C "$DEV_TOOLS_DIR" rev-parse --show-toplevel)
fi

FLAGS_FILE="$REPO_ROOT/flags.yml"

if [ ! -f "$FLAGS_FILE" ]; then
  echo "Error: $FLAGS_FILE does not exist. Run 'make setup <node|python>' first."
  exit 1
fi

if grep -qE "^\s*-\s+key:\s+$KEY\s*$" "$FLAGS_FILE"; then
  echo "Error: flag '$KEY' already declared in flags.yml"
  exit 1
fi

OWNER=$(git -C "$REPO_ROOT" config user.email || echo "unknown")
TODAY=$(date -u +%Y-%m-%d)
CLEANUP_BY=$(date -u -d "+90 days" +%Y-%m-%d 2>/dev/null || date -u -v+90d +%Y-%m-%d)
BRANCH=$(git -C "$REPO_ROOT" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
ISSUE=$(echo "$BRANCH" | grep -oE '^[a-z]+-[0-9]+' | tr '[:lower:]' '[:upper:]' || true)

# Convert "flags: []" to "flags:" so we can append entries.
if grep -qE '^flags:\s*\[\]\s*$' "$FLAGS_FILE"; then
  # Portable in-place edit (handles GNU and BSD sed).
  TMP=$(mktemp)
  sed 's/^flags:[[:space:]]*\[\][[:space:]]*$/flags:/' "$FLAGS_FILE" > "$TMP"
  mv "$TMP" "$FLAGS_FILE"
fi

{
  echo "  - key: $KEY"
  echo "    description: TODO describe what this flag controls"
  echo "    owner: $OWNER"
  echo "    created: $TODAY"
  if [ -n "$ISSUE" ]; then
    echo "    issue: $ISSUE"
  fi
  echo "    default_local: true"
  echo "    cleanup_by: $CLEANUP_BY"
} >> "$FLAGS_FILE"

echo "✅ Added flag '$KEY' to $FLAGS_FILE"
echo ""
echo "Next steps:"
echo "  1. Edit the description in flags.yml"
echo "  2. Run 'make flag-sync' to create it in PostHog"
echo "  3. Use it from code: isFlagEnabled('$KEY', distinctId, posthog)"
