# Dev Tools

A collection of development and deployment tools for managing releases, features, and hotfixes across multiple repositories.

## Features

- **Release Management**: Automated version bumping, tagging, and release creation
- **Feature Branch Deployments**: Deploy feature branches as separate Cloud Run services with URLs like `app-my-feature.spinplates.io`
- **Hotfix Management**: Quick hotfix creation and deployment
- **Multi-Repository Support**: Manage releases across multiple related repositories

## Quick Start

### Feature Branch Deployments

Deploy feature branches as separate Cloud Run services with automatic URL generation:

```bash
# Set up the infrastructure (one-time)
./scripts/setup-feature-loadbalancer.sh

# Set up feature deployment in your web-app repo
cp templates/cloudbuild-feature.yaml cloudbuild-feature.yaml

# Deploy a feature
./scripts/deploy-feature.sh my-new-feature

# Clean up when done
./scripts/cleanup-feature.sh my-new-feature
```

Your feature will be available at: `https://app-my-new-feature.spinplates.io`

### Release Management

```bash
# Start a new release
./scripts/release.sh

# Create a hotfix
./scripts/release-hotfix.sh

# Apply version to all repos
./scripts/apply-version.sh
```

## Available Scripts

### Feature Deployment Scripts

- `setup-feature-loadbalancer.sh` - Set up the load balancer and proxy for feature deployments
- `deploy-feature.sh` - Deploy a feature branch to Cloud Run
- `cleanup-feature.sh` - Remove a feature deployment

### Release Management Scripts

- `release.sh` - Start a new release
- `release-hotfix.sh` - Create a hotfix release
- `apply-version.sh` - Apply version to all repositories
- `tag-release.sh` - Tag and push a release
- `finish-feature.sh` - Finish a feature branch

### Utility Scripts

- `update-dev-tools.sh` - Update this dev-tools repository
- `start-feature.sh` - Start a new feature branch
- `start-hotfix.sh` - Start a new hotfix branch

## Architecture

### Feature Deployments

The feature deployment system provides:

- **Isolated Environments**: Each feature gets its own Cloud Run service
- **Automatic URLs**: Features are accessible at `app-<feature-name>.spinplates.io`
- **Production Safety**: Complete isolation from production environments
- **Easy Cleanup**: Simple commands to remove feature deployments

```
User Request: app-my-feature.spinplates.io
    ↓
Cloud Load Balancer (SSL termination)
    ↓
Feature Proxy Service
    ↓
Cloud Run Service: web-app-my-feature
```

### URLs

- **Production**: `https://app.spinplates.io` (existing)
- **QA**: `https://app-qa.spinplates.io` (existing)
- **Dev**: `https://app-dev.spinplates.io` (existing)
- **Features**: `https://app-<feature-name>.spinplates.io` (new)

## Configuration

### Prerequisites

- Google Cloud SDK installed and configured
- Access to a GCP project with Cloud Run and Load Balancer APIs enabled
- DNS access for `*.spinplates.io` domain

### Environment Variables

The scripts use your current `gcloud` configuration for:
- Project ID
- Region (defaults to `us-central1`)
- Authentication

## Usage Examples

### Complete Feature Workflow

```bash
# 1. Start a new feature
./scripts/start-feature.sh user-profile

# 2. Make changes and commit
git add .
git commit -m "Add user profile page"

# 3. Deploy the feature
./scripts/deploy-feature.sh user-profile

# 4. Share the URL with your team
# https://app-user-profile.spinplates.io

# 5. Clean up when done
./scripts/cleanup-feature.sh user-profile
```

### Release Workflow

```bash
# 1. Start a release
./scripts/release.sh

# 2. Apply version to all repos
./scripts/apply-version.sh

# 3. Tag and push
./scripts/tag-release.sh
```

## Documentation

- [Feature Deployment Guide](FEATURE_DEPLOYMENT.md) - Detailed guide for feature branch deployments
- [Makefile](Makefile) - Available make targets and shortcuts

## Contributing

This repository is used as a submodule in multiple projects. To update:

1. Make changes to the scripts
2. Commit and push to this repository
3. Update the submodule in dependent repositories:
   ```bash
   git submodule update --remote dev-tools
   git add dev-tools
   git commit -m "Update dev-tools"
   git push
   ```
