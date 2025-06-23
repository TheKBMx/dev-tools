# Feature Branch Deployment System

This system allows you to deploy feature branches as separate Cloud Run services with URLs like `app-my-feature.spinplates.io`, similar to Firebase's hosting previews.

## Overview

The feature deployment system consists of:

1. **Feature Proxy Service**: A reverse proxy deployed on Cloud Run that routes requests based on subdomains
2. **Load Balancer**: A Google Cloud Load Balancer that handles SSL termination and routing
3. **Feature Deployments**: Individual Cloud Run services for each feature branch

## URLs

- **Production**: `https://app.spinplates.io` (existing)
- **QA**: `https://app-qa.spinplates.io` (existing)
- **Dev**: `https://app-dev.spinplates.io` (existing)
- **Features**: `https://app-<feature-name>.spinplates.io` (new)

## Setup

### 1. Initial Setup (One-time)

Run the load balancer setup script to deploy the proxy and configure the load balancer:

```bash
./scripts/setup-feature-loadbalancer.sh
```

This script will:
- Create a static IP for the load balancer
- Deploy the feature proxy service
- Set up health checks and backend services
- Configure the load balancer with SSL certificates
- Create forwarding rules

**Important**: This load balancer is completely separate from your production app and will NOT interfere with existing traffic.

### 2. DNS Configuration

After running the setup script, you'll need to configure DNS. The script will provide you with a static IP address and suggest several options:

#### Option 1: Separate Subdomain (Recommended)
Point `features.spinplates.io` to the load balancer IP, then access features at:
- `https://my-feature.features.spinplates.io`

#### Option 2: Same Domain with Proper Routing
Point `*.spinplates.io` to the load balancer IP, ensuring your existing production load balancer has higher priority.

#### Option 3: Custom Domain
Use a completely different domain for features (e.g., `*.your-feature-domain.com`).

### 3. Per-Repository Setup

In your web-app repository, copy the Cloud Build template:

```bash
cp templates/cloudbuild-feature.yaml cloudbuild-feature.yaml
```

This creates a `cloudbuild-feature.yaml` file configured for your web-app. Commit and push this file to your repository.

## Usage

### Deploy a Feature

```bash
./scripts/deploy-feature.sh <feature-name>
```

Example:
```bash
./scripts/deploy-feature.sh my-new-feature
```

This will:
1. Build your feature branch
2. Deploy it as a Cloud Run service named `web-app-my-new-feature`
3. Make it available at `https://app-my-new-feature.spinplates.io` (or your configured domain)

### Clean Up a Feature

```bash
./scripts/cleanup-feature.sh <feature-name>
```

Example:
```bash
./scripts/cleanup-feature.sh my-new-feature
```

This will delete the Cloud Run service and clean up associated resources.

## Architecture

```
User Request: app-my-feature.spinplates.io
    ↓
Cloud Load Balancer (SSL termination)
    ↓
Feature Proxy Service
    ↓
Cloud Run Service: web-app-my-feature
```

## Production Isolation

- **Production services** use "always on" instances and are completely isolated
- **Feature deployments** are separate, isolated containers
- No interference between production and feature environments
- Feature deployments can be created and destroyed without affecting production
- The feature load balancer is completely separate from your production infrastructure

## Customization

### Proxy Server

The proxy server template is located at `templates/feature-proxy-server.js`. You can customize:

- Routing logic
- Error handling
- Logging
- Health check responses
- Domain patterns (supports multiple formats)

### Cloud Build Configuration

The Cloud Build template is located at `templates/cloudbuild-feature.yaml`. You can customize:

- Build steps
- Environment variables
- Resource allocation
- Deployment settings

### Domain Configuration

The proxy server supports multiple domain patterns:

1. **Original**: `app-<feature>.spinplates.io`
2. **Separate subdomain**: `<feature>.features.spinplates.io`
3. **Custom domain**: `<feature>.<your-domain>.com`

To use a custom domain, set the `CUSTOM_FEATURE_DOMAIN` environment variable on the proxy service.

## Troubleshooting

### Feature Not Found

If you get a "Feature deployment not found" error:

1. Check that the feature was deployed successfully
2. Verify the feature name matches exactly
3. Wait a few minutes for the deployment to fully propagate

### DNS Issues

If the subdomain doesn't resolve:

1. Verify DNS is configured correctly for your chosen option
2. Check that the load balancer setup completed successfully
3. Allow time for DNS propagation (can take up to 24 hours)

### Load Balancer Issues

If the load balancer isn't working:

1. Check that the feature proxy service is running
2. Verify health checks are passing
3. Check SSL certificate configuration
4. Review load balancer logs in Google Cloud Console

### Production Interference

If you're concerned about production interference:

1. The feature load balancer is completely separate
2. Use Option 1 (separate subdomain) for maximum isolation
3. Your existing production app will continue working normally
4. Feature deployments use different Cloud Run services and URLs 