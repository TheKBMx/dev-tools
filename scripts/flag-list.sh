#!/bin/bash
set -e

# Lists flags declared locally in flags.yml alongside their current state in PostHog.
# Useful for spotting drift (declared locally but missing in PostHog, or vice versa).
#
# Usage: make flag-list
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
  echo "Error: $FLAGS_FILE does not exist."
  exit 1
fi

if [ -f "$REPO_ROOT/.env" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$REPO_ROOT/.env"
  set +a
fi

if [ -z "$POSTHOG_API_KEY" ] || [ -z "$POSTHOG_PROJECT_ID" ]; then
  echo "Error: POSTHOG_API_KEY and POSTHOG_PROJECT_ID must be set."
  exit 1
fi

HOST="${POSTHOG_HOST:-https://us.posthog.com}"
BASE="$HOST/api/projects/$POSTHOG_PROJECT_ID/feature_flags"

LOCAL_JSON=$(python3 -c '
import sys, json, yaml
with open(sys.argv[1]) as f:
    data = yaml.safe_load(f) or {}
print(json.dumps(data.get("flags") or []))
' "$FLAGS_FILE")

REMOTE_JSON=$(curl -sS -H "Authorization: Bearer $POSTHOG_API_KEY" "$BASE/?limit=1000")

printf "%-40s %-12s %-12s %-12s\n" "KEY" "LOCAL" "POSTHOG" "ROLLOUT"
printf "%-40s %-12s %-12s %-12s\n" "---" "-----" "-------" "-------"

# Local flags first.
echo "$LOCAL_JSON" | jq -r '.[].key' | while read -r KEY; do
  DEFAULT=$(echo "$LOCAL_JSON" | jq -r --arg k "$KEY" '.[] | select(.key==$k) | .default_local')
  REMOTE=$(echo "$REMOTE_JSON" | jq -r --arg k "$KEY" '.results[]? | select(.key==$k)')
  if [ -z "$REMOTE" ]; then
    printf "%-40s %-12s %-12s %-12s\n" "$KEY" "$DEFAULT" "MISSING" "-"
  else
    ROLLOUT=$(echo "$REMOTE" | jq -r '.filters.groups[0].rollout_percentage // 0')
    ACTIVE=$(echo "$REMOTE" | jq -r '.active')
    printf "%-40s %-12s %-12s %-12s\n" "$KEY" "$DEFAULT" "$ACTIVE" "${ROLLOUT}%"
  fi
done

# Remote-only flags (drift in the other direction).
LOCAL_KEYS=$(echo "$LOCAL_JSON" | jq -r '.[].key')
echo "$REMOTE_JSON" | jq -r '.results[]?.key' | while read -r KEY; do
  if ! echo "$LOCAL_KEYS" | grep -qFx "$KEY"; then
    ROLLOUT=$(echo "$REMOTE_JSON" | jq -r --arg k "$KEY" '.results[] | select(.key==$k) | .filters.groups[0].rollout_percentage // 0')
    printf "%-40s %-12s %-12s %-12s\n" "$KEY" "MISSING" "remote" "${ROLLOUT}%"
  fi
done
