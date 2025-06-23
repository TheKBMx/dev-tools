#!/bin/bash
set -e

FEATURE="$1"
PROJECT_ID="${2:-$(gcloud config get-value project)}"
REGION="${3:-us-central1}"

if [ -z "$FEATURE" ]; then
  echo "Feature name required. Usage: make cleanup-feature your-feature [project-id] [region]"
  exit 1
fi

# Sanitize feature name
FEATURE_SANITIZED=$(echo "$FEATURE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-\|-$//g')

echo "🗑️  Cleaning up feature: $FEATURE"
echo "📦 Project: $PROJECT_ID"
echo "🌍 Region: $REGION"
echo "🔗 Sanitized name: $FEATURE_SANITIZED"

# Delete Cloud Run service
echo "🗑️  Deleting Cloud Run service..."
gcloud run services delete "web-app-$FEATURE_SANITIZED" \
  --region "$REGION" \
  --project "$PROJECT_ID" \
  --quiet || echo "⚠️  Service not found or already deleted"

# Delete container images
echo "🗑️  Cleaning up container images..."
gcloud container images list-tags "gcr.io/$PROJECT_ID/web-app-$FEATURE_SANITIZED" \
  --format "value(digest)" | while read digest; do
  gcloud container images delete "gcr.io/$PROJECT_ID/web-app-$FEATURE_SANITIZED@$digest" \
    --quiet || true
done

# Delete the image repository if it exists
gcloud container images delete "gcr.io/$PROJECT_ID/web-app-$FEATURE_SANITIZED" \
  --quiet || echo "⚠️  Image repository not found or already deleted"

echo "✅ Cleanup completed for feature: $FEATURE" 