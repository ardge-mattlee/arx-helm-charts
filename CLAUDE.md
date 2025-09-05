# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a Helm charts repository for ARX infrastructure, designed to house multiple charts for Flux GitOps, Kubernetes operators, and cloud-native tooling. Currently contains one chart `arx-flux` which provides a complete GitOps stack that includes:

- Flux bootstrap job for GitOps setup
- Internal Git server deployment for private repositories
- SSH key generation and management
- Image registry authentication

## Chart Structure

Charts follow standard Helm conventions. The current chart `arx-flux` is located at `charts/arx-flux/`:
- `Chart.yaml` - Chart metadata (version 1.0.0, app version 2.6.4)
- `values.yaml` - Default configuration values
- `values.schema.json` - JSON schema for values validation
- `templates/` - Kubernetes manifest templates

## Common Development Commands

### Helm Operations
```bash
# Lint the chart
helm lint charts/arx-flux/

# Template rendering for testing
helm template test charts/arx-flux/ \
  --set imageRegistry.username=your-username \
  --set imageRegistry.password=your-password

# Install locally for development
helm install my-gitops ./charts/arx-flux/ \
  --set imageRegistry.username="your-registry-username" \
  --set imageRegistry.password="your-registry-password" \
  --namespace flux-system \
  --create-namespace
```

### Development Workflow
- Charts are designed to be self-contained with all dependencies
- The chart creates Jobs with Helm hooks (post-install, post-upgrade)
- SSH key generation happens via separate Job with appropriate RBAC

## Key Configuration Areas

### Image Registry (`values.yaml`)
- `imageRegistry.url` - Container registry URL (default: ghcr.io)
- `imageRegistry.username/password` - Registry authentication

### Git Server (`values.yaml`) 
- `gitServer.image` - Git server container image
- `gitServer.storage` - Persistent storage configuration
- `gitServer.resources` - Resource requests/limits

### Flux Bootstrap
- Uses Flux CLI v2.6.4 to bootstrap GitOps
- Configured to use internal Git server via SSH
- Bootstrap job waits for Git server readiness before execution

## Architecture Notes

The chart implements a multi-stage deployment:
1. SSH key generation job creates authentication secrets
2. Git server deployment provides internal Git hosting
3. Flux bootstrap job configures GitOps pointing to internal Git server

All components use appropriate security contexts and RBAC permissions. The Git server uses persistent storage and includes both SSH (port 22) and HTTP (port 80) interfaces.
