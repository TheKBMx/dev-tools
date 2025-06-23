#!/bin/bash
set -e

FEATURE="$1"
PROJECT_ID="${2:-$(gcloud config get-value project)}"
REGION="${3:-us-central1}"

if [ -z "$FEATURE" ]; then
  echo "Feature name required. Usage: make deploy-feature your-feature [project-id] [region]"
  exit 1
fi

# Sanitize feature name for use in URLs and service names
FEATURE_SANITIZED=$(echo "$FEATURE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-\|-$//g')

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
  echo "❌ Error: Not in a git repository"
  exit 1
fi

# Get current branch
CURRENT_BRANCH=$(git branch --show-current)

# Check if we're on a feature branch
if [[ ! "$CURRENT_BRANCH" =~ ^feature/ ]]; then
  echo "❌ Error: Must be on a feature branch (feature/*) to deploy"
  echo "Current branch: $CURRENT_BRANCH"
  exit 1
fi

# Extract feature name from branch
BRANCH_FEATURE=$(echo "$CURRENT_BRANCH" | sed 's/^feature\///')

if [ "$FEATURE" != "$BRANCH_FEATURE" ]; then
  echo "❌ Error: Feature name '$FEATURE' doesn't match current branch '$CURRENT_BRANCH'"
  exit 1
fi

echo "🚀 Deploying feature: $FEATURE"
echo "📦 Project: $PROJECT_ID"
echo "🌍 Region: $REGION"
echo "🔗 Sanitized name: $FEATURE_SANITIZED"

# Check if Cloud Build configuration exists
if [ ! -f "cloudbuild-feature.yaml" ]; then
  echo "❌ Error: cloudbuild-feature.yaml not found in current directory"
  echo "Please run 'make setup-feature-deploy' first to create the configuration"
  exit 1
fi

# Get the latest commit SHA
COMMIT_SHA=$(git rev-parse HEAD)
SHORT_SHA=$(git rev-parse --short HEAD)

echo "📝 Commit: $SHORT_SHA"

# Trigger Cloud Build
echo "🔨 Triggering Cloud Build..."
gcloud builds submit \
  --config cloudbuild-feature.yaml \
  --substitutions=_FEATURE_NAME="$FEATURE_SANITIZED",_COMMIT_SHA="$COMMIT_SHA",_BRANCH_NAME="$CURRENT_BRANCH" \
  --project "$PROJECT_ID"

# Wait for deployment to complete
echo "⏳ Waiting for deployment to complete..."
sleep 10

# Get the service URL
SERVICE_URL=$(gcloud run services describe "web-app-$FEATURE_SANITIZED" \
  --region "$REGION" \
  --project "$PROJECT_ID" \
  --format "value(status.url)" 2>/dev/null || echo "")

if [ -n "$SERVICE_URL" ]; then
  echo "✅ Deployment successful!"
  echo "🌐 Service URL: $SERVICE_URL"
  echo "🔗 Feature URL: https://app-$FEATURE_SANITIZED.spinplates.io"
  echo ""
  echo "📋 Share this URL with your team:"
  echo "   https://app-$FEATURE_SANITIZED.spinplates.io"
  echo ""
  echo "🗑️  To clean up when done:"
  echo "   make cleanup-feature $FEATURE"
else
  echo "❌ Deployment failed or service not found"
  exit 1
fi 