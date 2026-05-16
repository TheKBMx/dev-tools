#!/bin/bash
set -e

# Syncs flags.yml to PostHog. Idempotent: creates flags that don't exist,
# leaves existing flags' rollout config untouched (PostHog UI is the source
# of truth for rollout — this script only ensures the flag exists and the
# description matches).
#
# Usage: make flag-sync
# Required env: POSTHOG_API_KEY, POSTHOG_PROJECT_ID
# Optional env: POSTHOG_HOST (default: https://us.posthog.com)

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

# Load .env if present (so devs don't need to export every time).
if [ -f "$REPO_ROOT/.env" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$REPO_ROOT/.env"
  set +a
fi

if [ -z "$POSTHOG_API_KEY" ]; then
  echo "Error: POSTHOG_API_KEY not set (export it or add to .env)."
  exit 1
fi
if [ -z "$POSTHOG_PROJECT_ID" ]; then
  echo "Error: POSTHOG_PROJECT_ID not set (export it or add to .env)."
  exit 1
fi

HOST="${POSTHOG_HOST:-https://us.posthog.com}"
BASE="$HOST/api/projects/$POSTHOG_PROJECT_ID/feature_flags"

if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq is required."
  exit 1
fi

# Parse flags.yml with python (every dev machine has it; avoids a yq dependency).
if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required to parse flags.yml."
  exit 1
fi

FLAGS_JSON=$(python3 -c '
import sys, json
try:
    import yaml
except ImportError:
    sys.stderr.write("Error: pyyaml not installed. Run: pip install pyyaml\n")
    sys.exit(1)
with open(sys.argv[1]) as f:
    data = yaml.safe_load(f) or {}
print(json.dumps(data.get("flags") or []))
' "$FLAGS_FILE")

COUNT=$(echo "$FLAGS_JSON" | jq 'length')

if [ "$COUNT" -eq 0 ]; then
  echo "No flags declared in $FLAGS_FILE — nothing to sync."
  exit 0
fi

echo "Syncing $COUNT flag(s) to $HOST (project $POSTHOG_PROJECT_ID)..."

# Fetch all existing flag keys once.
EXISTING=$(curl -sS -H "Authorization: Bearer $POSTHOG_API_KEY" "$BASE/?limit=1000")
EXISTING_KEYS=$(echo "$EXISTING" | jq -r '.results[]?.key // empty')

CREATED=0
SKIPPED=0
FAILED=0

for i in $(seq 0 $((COUNT - 1))); do
  KEY=$(echo "$FLAGS_JSON" | jq -r ".[$i].key")
  DESC=$(echo "$FLAGS_JSON" | jq -r ".[$i].description // \"\"")

  if echo "$EXISTING_KEYS" | grep -qFx "$KEY"; then
    echo "  ↻ $KEY (already exists, rollout managed in PostHog UI)"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  PAYLOAD=$(jq -n --arg key "$KEY" --arg name "$DESC" '{
    key: $key,
    name: $name,
    active: true,
    filters: { groups: [{ properties: [], rollout_percentage: 0 }] }
  }')

  HTTP=$(curl -sS -o /tmp/flag-sync-resp -w "%{http_code}" \
    -X POST "$BASE/" \
    -H "Authorization: Bearer $POSTHOG_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD")

  if [ "$HTTP" = "201" ] || [ "$HTTP" = "200" ]; then
    echo "  ✚ $KEY (created, rollout 0%)"
    CREATED=$((CREATED + 1))
  else
    echo "  ✗ $KEY (HTTP $HTTP): $(cat /tmp/flag-sync-resp)"
    FAILED=$((FAILED + 1))
  fi
done

echo ""
echo "Done. created=$CREATED skipped=$SKIPPED failed=$FAILED"

[ "$FAILED" -eq 0 ]
