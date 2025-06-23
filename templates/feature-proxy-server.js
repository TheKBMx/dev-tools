const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');

const app = express();
const PORT = process.env.PORT || 8080;

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy', service: 'feature-proxy' });
});

// Parse the hostname to extract feature name
function getFeatureName(hostname) {
  // Support multiple domain patterns:
  // 1. app-feature.spinplates.io (original)
  // 2. feature-name.features.spinplates.io (separate subdomain)
  // 3. feature-name.your-feature-domain.com (custom domain)
  
  let match;
  
  // Pattern 1: app-feature.spinplates.io
  match = hostname.match(/^app-([^.]+)\./);
  if (match) return match[1];
  
  // Pattern 2: feature-name.features.spinplates.io
  match = hostname.match(/^([^.]+)\.features\./);
  if (match) return match[1];
  
  // Pattern 3: feature-name.your-feature-domain.com (custom domain)
  // This will match any subdomain pattern, you can customize as needed
  const customDomain = process.env.CUSTOM_FEATURE_DOMAIN;
  if (customDomain) {
    match = hostname.match(new RegExp(`^([^.]+)\\.${customDomain.replace(/\./g, '\\.')}$`));
    if (match) return match[1];
  }
  
  return null;
}

// Main proxy middleware
app.use('*', (req, res, next) => {
  const hostname = req.get('host');
  const featureName = getFeatureName(hostname);
  
  if (!featureName) {
    return res.status(400).json({ 
      error: 'Invalid hostname format',
      message: 'Expected formats: app-<feature-name>.spinplates.io, <feature-name>.features.spinplates.io, or <feature-name>.<custom-domain>',
      hostname: hostname
    });
  }

  // Construct the target Cloud Run service URL
  const targetUrl = `https://web-app-${featureName}-${process.env.PROJECT_ID}.run.app`;
  
  console.log(`Proxying ${hostname} -> ${targetUrl}`);
  
  // Create proxy middleware for this request
  const proxy = createProxyMiddleware({
    target: targetUrl,
    changeOrigin: true,
    logLevel: 'info',
    onError: (err, req, res) => {
      console.error(`Proxy error for ${hostname}:`, err.message);
      res.status(502).json({ 
        error: 'Feature deployment not found or unavailable',
        feature: featureName,
        message: 'The feature deployment may not exist or may be starting up. Please check that the feature was deployed successfully.'
      });
    }
  });
  
  proxy(req, res, next);
});

app.listen(PORT, () => {
  console.log(`Feature proxy server listening on port ${PORT}`);
  console.log(`Project ID: ${process.env.PROJECT_ID || 'not set'}`);
  console.log(`Custom domain: ${process.env.CUSTOM_FEATURE_DOMAIN || 'not set'}`);
  console.log(`Supported patterns:`);
  console.log(`  - app-<feature>.spinplates.io`);
  console.log(`  - <feature>.features.spinplates.io`);
  if (process.env.CUSTOM_FEATURE_DOMAIN) {
    console.log(`  - <feature>.${process.env.CUSTOM_FEATURE_DOMAIN}`);
  }
}); 