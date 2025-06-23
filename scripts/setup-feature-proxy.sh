#!/bin/bash
set -e

PROJECT_ID="${1:-$(gcloud config get-value project)}"
REGION="${2:-us-central1}"

echo "🌐 Setting up feature branch proxy for project: $PROJECT_ID"

# Create a Cloud Run service that acts as a reverse proxy
cat > /tmp/feature-proxy.yaml << 'EOF'
apiVersion: serving.knative.dev/v1
kind: Service
metadata:
  name: feature-proxy
  annotations:
    run.googleapis.com/ingress: all
    run.googleapis.com/allow-unauthenticated: "true"
spec:
  template:
    metadata:
      annotations:
        run.googleapis.com/execution-environment: gen2
    spec:
      containerConcurrency: 1000
      timeoutSeconds: 300
      containers:
      - image: gcr.io/cloudrun/hello
        ports:
        - containerPort: 8080
        env:
        - name: PORT
          value: "8080"
        resources:
          limits:
            cpu: "1"
            memory: "512Mi"
EOF

# Deploy the proxy service
echo "🚀 Deploying feature proxy service..."
gcloud run services replace /tmp/feature-proxy.yaml \
  --region "$REGION" \
  --project "$PROJECT_ID"

# Create a Cloud Function to handle dynamic routing
cat > /tmp/feature-router.js << 'EOF'
const functions = require('@google-cloud/functions-framework');
const fetch = require('node-fetch');

functions.http('featureRouter', async (req, res) => {
  // Enable CORS
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    res.status(200).send('');
    return;
  }

  const host = req.headers.host;
  const url = req.url;
  
  // Extract feature name from subdomain
  // app-featurename.spinplates.io -> featurename
  const subdomainMatch = host.match(/^app-([^.]+)\.spinplates\.io$/);
  
  if (!subdomainMatch) {
    res.status(404).send('Feature not found');
    return;
  }
  
  const featureName = subdomainMatch[1];
  const targetService = `web-app-${featureName}`;
  
  try {
    // Get the Cloud Run service URL
    const { exec } = require('child_process');
    const util = require('util');
    const execAsync = util.promisify(exec);
    
    const { stdout } = await execAsync(
      `gcloud run services describe ${targetService} --region=us-central1 --format="value(status.url)"`
    );
    
    const targetUrl = stdout.trim();
    
    if (!targetUrl) {
      res.status(404).send(`Feature service ${targetService} not found`);
      return;
    }
    
    // Forward the request to the target service
    const targetResponse = await fetch(`${targetUrl}${url}`, {
      method: req.method,
      headers: req.headers,
      body: req.method !== 'GET' && req.method !== 'HEAD' ? req.body : undefined
    });
    
    // Forward the response
    res.status(targetResponse.status);
    
    // Copy headers
    targetResponse.headers.forEach((value, key) => {
      res.set(key, value);
    });
    
    const responseBody = await targetResponse.text();
    res.send(responseBody);
    
  } catch (error) {
    console.error('Error routing request:', error);
    res.status(500).send('Internal server error');
  }
});
EOF

# Create package.json for the Cloud Function
cat > /tmp/package.json << 'EOF'
{
  "name": "feature-router",
  "version": "1.0.0",
  "main": "index.js",
  "dependencies": {
    "@google-cloud/functions-framework": "^3.0.0",
    "node-fetch": "^2.6.1"
  }
}
EOF

echo "🔧 Setting up Cloud Function for dynamic routing..."
cd /tmp

# Deploy the Cloud Function
gcloud functions deploy feature-router \
  --runtime nodejs18 \
  --trigger-http \
  --allow-unauthenticated \
  --region "$REGION" \
  --project "$PROJECT_ID" \
  --entry-point featureRouter

# Get the function URL
FUNCTION_URL=$(gcloud functions describe feature-router \
  --region "$REGION" \
  --project "$PROJECT_ID" \
  --format "value(httpsTrigger.url)")

echo "✅ Feature proxy setup completed!"
echo ""
echo "🌐 Function URL: $FUNCTION_URL"
echo ""
echo "📋 Next steps:"
echo "1. Configure your DNS to point *.spinplates.io to this function"
echo "2. Or use a load balancer to route app-*.spinplates.io to this function"
echo "3. Deploy features using: make deploy-feature your-feature-name"

# Clean up temporary files
rm -f /tmp/feature-proxy.yaml /tmp/feature-router.js /tmp/package.json 