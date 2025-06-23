#!/bin/bash

# Setup script for feature branch load balancer and proxy
# This script deploys a reverse proxy and configures a load balancer for feature deployments only

set -e

PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
if [ -z "$PROJECT_ID" ]; then
    echo "Error: No Google Cloud project configured. Run 'gcloud config set project YOUR_PROJECT_ID'"
    exit 1
fi

REGION="us-central1"
FEATURE_PROXY_SERVICE="feature-proxy"
LOAD_BALANCER_NAME="feature-load-balancer"
STATIC_IP_NAME="feature-load-balancer-ip"
HEALTH_CHECK_NAME="feature-proxy-health-check"
BACKEND_SERVICE_NAME="feature-proxy-backend"
URL_MAP_NAME="feature-url-map"
HTTPS_PROXY_NAME="feature-https-proxy"
FORWARDING_RULE_NAME="feature-forwarding-rule"

echo "Setting up feature branch load balancer for project: $PROJECT_ID"
echo "Region: $REGION"
echo ""

# Step 1: Create static IP for the load balancer
echo "Creating static IP address..."
gcloud compute addresses create "$STATIC_IP_NAME" \
    --global \
    --ip-version=IPV4 \
    --quiet || echo "Static IP already exists"

STATIC_IP=$(gcloud compute addresses describe "$STATIC_IP_NAME" --global --format="value(address)")
echo "Static IP: $STATIC_IP"
echo ""

# Step 2: Deploy the feature proxy service
echo "Deploying feature proxy service..."

# Create temporary directory for proxy deployment
TEMP_DIR=$(mktemp -d)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/../templates"

# Copy proxy files
cp "$TEMPLATE_DIR/feature-proxy-server.js" "$TEMP_DIR/"
cp "$TEMPLATE_DIR/package.json" "$TEMP_DIR/"
cp "$TEMPLATE_DIR/Dockerfile" "$TEMP_DIR/"

# Deploy the proxy service
gcloud run deploy "$FEATURE_PROXY_SERVICE" \
    --source="$TEMP_DIR" \
    --region="$REGION" \
    --allow-unauthenticated \
    --port=8080 \
    --memory=512Mi \
    --cpu=1 \
    --max-instances=10 \
    --quiet

# Get the service URL
PROXY_URL=$(gcloud run services describe "$FEATURE_PROXY_SERVICE" --region="$REGION" --format="value(status.url)")

# Clean up temp directory
rm -rf "$TEMP_DIR"

echo "Feature proxy deployed at: $PROXY_URL"
echo ""

# Step 3: Create health check
echo "Creating health check..."
gcloud compute health-checks create http "$HEALTH_CHECK_NAME" \
    --port=8080 \
    --request-path="/health" \
    --quiet || echo "Health check already exists"
echo ""

# Step 4: Create backend service
echo "Creating backend service..."
gcloud compute backend-services create "$BACKEND_SERVICE_NAME" \
    --global \
    --load-balancing-scheme=EXTERNAL_MANAGED \
    --protocol=HTTP \
    --port-name=http \
    --health-checks="$HEALTH_CHECK_NAME" \
    --quiet || echo "Backend service already exists"

# Add the Cloud Run service as a backend
gcloud compute backend-services add-backend "$BACKEND_SERVICE_NAME" \
    --global \
    --address="$PROXY_URL" \
    --region="$REGION" \
    --quiet || echo "Backend already added"
echo ""

# Step 5: Create URL map
echo "Creating URL map..."
gcloud compute url-maps create "$URL_MAP_NAME" \
    --default-service="$BACKEND_SERVICE_NAME" \
    --quiet || echo "URL map already exists"
echo ""

# Step 6: Create HTTPS proxy
echo "Creating HTTPS proxy..."
gcloud compute target-https-proxies create "$HTTPS_PROXY_NAME" \
    --url-map="$URL_MAP_NAME" \
    --ssl-certificates="spinplates-io" \
    --quiet || echo "HTTPS proxy already exists"
echo ""

# Step 7: Create forwarding rule
echo "Creating forwarding rule..."
gcloud compute forwarding-rules create "$FORWARDING_RULE_NAME" \
    --global \
    --target-https-proxy="$HTTPS_PROXY_NAME" \
    --address="$STATIC_IP" \
    --ports=443 \
    --quiet || echo "Forwarding rule already exists"
echo ""

echo "✅ Feature branch load balancer setup complete!"
echo ""
echo "Load balancer details:"
echo "  Static IP: $STATIC_IP"
echo "  Load balancer: $LOAD_BALANCER_NAME"
echo "  Proxy service: $FEATURE_PROXY_SERVICE"
echo ""
echo "Feature deployments will be available at:"
echo "  https://app-<feature-name>.spinplates.io"
echo ""
echo "⚠️  IMPORTANT: This load balancer is completely separate from your production app"
echo "   Your existing production app will NOT be affected"
echo ""
echo "📋 DNS Configuration Options:"
echo ""
echo "Option 1 (Recommended): Use a separate subdomain for features"
echo "   Add a CNAME record for features.spinplates.io pointing to:"
echo "   $STATIC_IP"
echo "   Then update the proxy to handle: feature-<name>.features.spinplates.io"
echo ""
echo "Option 2: Use the same domain with proper routing"
echo "   Point *.spinplates.io to $STATIC_IP"
echo "   Ensure your existing production load balancer has higher priority"
echo ""
echo "Option 3: Use a completely different domain"
echo "   Point *.your-feature-domain.com to $STATIC_IP"
echo "   Update the proxy configuration accordingly" 