# ARX Platform Web

Static web frontend for the ARX platform user interface.

## Overview

This Helm chart deploys the ARX Platform Web application providing:
- **Static Web Frontend** for ARX platform user interface
- **Lightweight Deployment** optimized for static content serving
- **Production-ready Configuration** with minimal resource requirements
- **Zero-configuration Installation** - just install and go!

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+

## Quick Start

```bash
# Simple installation/upgrade - minimal configuration required!
helm upgrade --install arx-platform-web oci://ghcr.io/ardge-labs/charts/arx-platform-web \
  --namespace arx-system \
  --create-namespace

# Wait for platform web to be ready
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=arx-platform-web -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-web
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-web
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults for static web serving. Just install and go!

### Optional Customizations

```yaml
# Custom resource allocation and scaling
platformWeb:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-platform-web
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 200m
      memory: 128Mi
    requests:
      cpu: 100m
      memory: 64Mi
```

### Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `platformWeb.replicas` | Number of platform web replicas | `1` |
| `platformWeb.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-platform-web` |
| `platformWeb.image.tag` | Container image tag | `"dev"` |
| `platformWeb.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `platformWeb.resources.limits.cpu` | CPU limit | `100m` |
| `platformWeb.resources.limits.memory` | Memory limit | `64Mi` |
| `platformWeb.resources.requests.cpu` | CPU request | `50m` |
| `platformWeb.resources.requests.memory` | Memory request | `32Mi` |

## Architecture

### Deployment Flow

```
1. Helm Install
   └─► Platform Web Deployment
       ├─► Static Web Container (port 80)
       ├─► Service (ClusterIP on port 80)
       └─► Lightweight Resource Management
```

### Component Architecture

```
┌─────────────────┐    exposes  ┌──────────────┐
│ Platform Web    │◄────────────┤ Service      │
│ Application     │             │ (port 80)    │
└─────────────────┘             └──────────────┘
         │
         │ serves
         ▼
┌─────────────────┐
│ Static Web      │
│ Content         │
└─────────────────┘
```

### Key Components
- **Platform Web Application**: Static web server providing frontend user interface
- **Service**: ClusterIP service exposing the application on port 80
- **Resource Management**: Optimized resource limits and requests for static content
- **Lightweight Design**: Minimal overhead for efficient static content serving

## Accessing the Platform

### Service Access
```bash
# Port forward to platform web service
kubectl port-forward -n arx-system svc/arx-platform-web-arx-platform-web 8080:80

# View platform web in browser
open http://localhost:8080

# Test service connectivity
curl http://localhost:8080
```

### Logs Access (Debugging)
```bash
# View live logs
kubectl logs -n arx-system deployment/arx-platform-web-arx-platform-web -f

# View specific container logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-web

# Get recent logs
kubectl logs -n arx-system deployment/arx-platform-web-arx-platform-web --tail=100
```

## Monitoring & Observability

### Health Checks
```bash
# Check platform web pods
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-web

# Check platform web status
kubectl describe deployment -n arx-system -l app.kubernetes.io/name=arx-platform-web

# View platform web logs
kubectl logs -n arx-system deployment/arx-platform-web-arx-platform-web
```

### Common Commands
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-web

# Test connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-platform-web-arx-platform-web.arx-system.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-platform-web
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-platform-web oci://ghcr.io/ardge-labs/charts/arx-platform-web

# Upgrade with new values
helm upgrade arx-platform-web oci://ghcr.io/ardge-labs/charts/arx-platform-web \
  --set platformWeb.image.tag=v1.1.0

# Upgrade to specific version (if needed)
helm upgrade arx-platform-web oci://ghcr.io/ardge-labs/charts/arx-platform-web --version 0.2.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall arx-platform-web
```

## Troubleshooting

### Installation Issues

#### Platform Web Pod Not Starting
```bash
# Check pod status
kubectl describe pod -n arx-system -l app.kubernetes.io/name=arx-platform-web

# View pod logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-web

# Check image pull issues
kubectl get events -n arx-system --field-selector reason=Failed
```

#### Service Connection Issues
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-web

# Test endpoint connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-platform-web-arx-platform-web.arx-system.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-platform-web
```

### Runtime Issues

#### Platform Web Not Responding
```bash
# Check platform web status
kubectl describe deployment -n arx-system -l app.kubernetes.io/name=arx-platform-web

# View platform web logs
kubectl logs -n arx-system deployment/arx-platform-web-arx-platform-web -f

# Check platform web events
kubectl get events -n arx-system --field-selector involvedObject.name=arx-platform-web-arx-platform-web
```

### Debug Commands

```bash
# Check all platform web resources
kubectl get all -n arx-system -l app.kubernetes.io/instance=arx-platform-web

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Manual platform web restart
kubectl rollout restart deployment -n arx-system arx-platform-web-arx-platform-web
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`platformWeb.replicas`**: Number of platform web replicas (default: 1)
- **`platformWeb.image`**: Container image repository, tag, and pull policy
- **`platformWeb.resources`**: CPU and memory limits/requests for the platform web

### Example Values Override

```yaml
# Custom resource allocation
platformWeb:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-platform-web
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 200m
      memory: 128Mi
    requests:
      cpu: 100m
      memory: 64Mi
```

## License

This project is proprietary software owned by ARDGE Inc. See the [LICENSE](../../LICENSE) file for details.
