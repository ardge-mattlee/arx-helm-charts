# ARX Platform Core

Core application services for the ARX platform infrastructure.

## Overview

This Helm chart deploys the ARX Platform Core application providing:
- **Core Platform Services** for ARX infrastructure management
- **Production-ready Deployment** with resource management and health checks
- **Configurable Resources** with sensible defaults
- **Zero-configuration Installation** - just install and go!

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+

## Quick Start

```bash
# Simple installation/upgrade - minimal configuration required!
helm upgrade --install arx-platform-core oci://ghcr.io/ardge-labs/charts/arx-platform-core \
  --namespace arx-system \
  --create-namespace

# Wait for platform core to be ready
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=arx-platform-core -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-core
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-core
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults. Just install and go!

### Optional Customizations

```yaml
# Custom resource allocation and scaling
platformCore:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-platform-core
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 1000m
      memory: 512Mi
    requests:
      cpu: 200m
      memory: 256Mi
```

### Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `platformCore.replicas` | Number of platform core replicas | `1` |
| `platformCore.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-platform-core` |
| `platformCore.image.tag` | Container image tag | `"dev"` |
| `platformCore.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `platformCore.resources.limits.cpu` | CPU limit | `500m` |
| `platformCore.resources.limits.memory` | Memory limit | `256Mi` |
| `platformCore.resources.requests.cpu` | CPU request | `100m` |
| `platformCore.resources.requests.memory` | Memory request | `128Mi` |

## Architecture

### Deployment Flow

```
1. Helm Install
   └─► Platform Core Deployment
       ├─► Core Application Container
       ├─► Service (ClusterIP on port 80)
       └─► Resource Management & Health Checks
```

### Component Architecture

```
┌─────────────────┐    exposes  ┌──────────────┐
│ Platform Core   │◄────────────┤ Service      │
│ Application     │             │ (port 80)    │
└─────────────────┘             └──────────────┘
         │
         │ provides
         ▼
┌─────────────────┐
│ Core Platform   │
│ Services        │
└─────────────────┘
```

### Key Components
- **Platform Core Application**: Main application providing core platform services
- **Service**: ClusterIP service exposing the application on port 80
- **Resource Management**: Configured resource limits and requests
- **Health Monitoring**: Built-in health check endpoints (configurable)

## Accessing the Platform

### Service Access
```bash
# Port forward to platform core service
kubectl port-forward -n arx-system svc/arx-platform-core-arx-platform-core 8080:80

# View platform core in browser
open http://localhost:8080

# Test service connectivity
curl http://localhost:8080/healthz
```

### Logs Access (Debugging)
```bash
# View live logs
kubectl logs -n arx-system deployment/arx-platform-core-arx-platform-core -f

# View specific container logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Get recent logs
kubectl logs -n arx-system deployment/arx-platform-core-arx-platform-core --tail=100
```

## Monitoring & Observability

### Health Checks
```bash
# Check platform core pods
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Check platform core status
kubectl describe deployment -n arx-system -l app.kubernetes.io/name=arx-platform-core

# View platform core logs
kubectl logs -n arx-system deployment/arx-platform-core-arx-platform-core
```

### Common Commands
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Test connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-platform-core-arx-platform-core.arx-system.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-platform-core
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-platform-core oci://ghcr.io/ardge-labs/charts/arx-platform-core

# Upgrade with new values
helm upgrade arx-platform-core oci://ghcr.io/ardge-labs/charts/arx-platform-core \
  --set platformCore.image.tag=v1.1.0

# Upgrade to specific version (if needed)
helm upgrade arx-platform-core oci://ghcr.io/ardge-labs/charts/arx-platform-core --version 0.2.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall arx-platform-core
```

## Troubleshooting

### Installation Issues

#### Platform Core Pod Not Starting
```bash
# Check pod status
kubectl describe pod -n arx-system -l app.kubernetes.io/name=arx-platform-core

# View pod logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Check image pull issues
kubectl get events -n arx-system --field-selector reason=Failed
```

#### Service Connection Issues
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Test endpoint connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-platform-core-arx-platform-core.arx-system.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-platform-core
```

### Runtime Issues

#### Platform Core Not Responding
```bash
# Check platform core status
kubectl describe deployment -n arx-system -l app.kubernetes.io/name=arx-platform-core

# View platform core logs
kubectl logs -n arx-system deployment/arx-platform-core-arx-platform-core -f

# Check platform core events
kubectl get events -n arx-system --field-selector involvedObject.name=arx-platform-core-arx-platform-core
```

### Debug Commands

```bash
# Check all platform core resources
kubectl get all -n arx-system -l app.kubernetes.io/instance=arx-platform-core

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Manual platform core restart
kubectl rollout restart deployment -n arx-system arx-platform-core-arx-platform-core
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`platformCore.replicas`**: Number of platform core replicas (default: 1)
- **`platformCore.image`**: Container image repository, tag, and pull policy
- **`platformCore.resources`**: CPU and memory limits/requests for the platform core

### Example Values Override

```yaml
# Custom resource allocation
platformCore:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-platform-core
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 1000m
      memory: 512Mi
    requests:
      cpu: 200m
      memory: 256Mi
```

## License

This project is proprietary software owned by ARDGE Inc. See the [LICENSE](../../LICENSE) file for details.
