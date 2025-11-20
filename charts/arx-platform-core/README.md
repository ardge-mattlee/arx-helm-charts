# ARX Platform Core

Core application services for the ARX platform infrastructure.

## Overview

This Helm chart deploys the ARX Platform Core application as a DaemonSet providing:
- **Core Platform Services** for ARX infrastructure management on every node
- **Node-local Socket Access** via bind-mounted `/var/run/arx` directory
- **Production-ready DaemonSet** with resource management and health checks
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
kubectl rollout status daemonset -l app.kubernetes.io/name=arx-platform-core -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-core
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-core
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults. Just install and go!

### Optional Customizations

```yaml
# Custom resource allocation
platformCore:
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
| `platformCore.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-platform-core` |
| `platformCore.image.tag` | Container image tag | `"dev"` |
| `platformCore.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `platformCore.resources.limits.cpu` | CPU limit | `500m` |
| `platformCore.resources.limits.memory` | Memory limit | `256Mi` |
| `platformCore.resources.requests.cpu` | CPU request | `100m` |
| `platformCore.resources.requests.memory` | Memory request | `128Mi` |

## Architecture

### DaemonSet Deployment Flow

```
1. Helm Install
   └─► Platform Core DaemonSet (runs on every node)
       ├─► Core Application Container
       ├─► Host Volume Mount (/var/run/arx)
       ├─► Service (ClusterIP on port 50000)
       └─► Resource Management & Health Checks
```

### Component Architecture

```
┌─────────────────┐    exposes  ┌──────────────┐
│ Platform Core   │◄────────────┤ Service      │
│ Application     │             │ (port 50000) │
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
- **Platform Core Application**: Main application running as DaemonSet on every node
- **Host Volume Mount**: Bind mount of host's `/var/run/arx` directory for socket access
- **Service**: ClusterIP service exposing the application on port 50000
- **Resource Management**: Configured resource limits and requests
- **Health Monitoring**: Liveness probe (`/healthz`) and readiness probe (`/readyz`) for automatic recovery

## Accessing the Platform

### Service Access
```bash
# Port forward to platform core service
kubectl port-forward -n arx-system svc/arx-platform-core-arx-platform-core 50000:50000

# View platform core in browser
open http://localhost:50000

# Test service connectivity
curl http://localhost:50000/healthz
```

### Logs Access (Debugging)
```bash
# View live logs from all nodes
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core -f

# View logs from specific node
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core --tail=100

# View logs from all pods in daemonset
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core --all-containers=true
```

## Monitoring & Observability

### Automatic Health Monitoring

The platform core includes two health check endpoints:

- **`/healthz`** (Liveness Probe) - Checks if the application is alive
  - Initial delay: 10 seconds
  - Check interval: every 10 seconds
  - Container restarts after 3 consecutive failures

- **`/readyz`** (Readiness Probe) - Checks if the application is ready to serve traffic
  - Initial delay: 5 seconds
  - Check interval: every 5 seconds
  - Pod marked as `NotReady` after 3 consecutive failures

### Health Checks
```bash
# Check platform core pods (should have one per node)
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Check pod readiness status
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-core -o wide

# Check daemonset status
kubectl describe daemonset -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Check probe configuration
kubectl describe pod -n arx-system -l app.kubernetes.io/name=arx-platform-core | grep -A 10 Probes

# View platform core logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core
```

### Common Commands
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Test health endpoints
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-platform-core-arx-platform-core.arx-system.svc.cluster.local:50000/healthz
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-platform-core-arx-platform-core.arx-system.svc.cluster.local:50000/readyz

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-platform-core

# Watch pod status and probe results
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-core -w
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
# Check daemonset status
kubectl describe daemonset -n arx-system -l app.kubernetes.io/name=arx-platform-core

# View platform core logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-core -f

# Check platform core events
kubectl get events -n arx-system --field-selector involvedObject.kind=Pod
```

### Debug Commands

```bash
# Check all platform core resources
kubectl get all -n arx-system -l app.kubernetes.io/instance=arx-platform-core

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Manual platform core restart
kubectl rollout restart daemonset -n arx-system arx-platform-core-arx-platform-core
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`platformCore.image`**: Container image repository, tag, and pull policy
- **`platformCore.resources`**: CPU and memory limits/requests for the platform core
- **Host Volume Mount**: Automatically bind-mounts host's `/var/run/arx` directory

### Example Values Override

```yaml
# Custom resource allocation
platformCore:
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
