# ARX Operator Models

Kubernetes operator for managing AI models on the ARX platform.

## Overview

This Helm chart deploys a Kubernetes operator for AI model management:
- **ARX Models Operator Controller** for model lifecycle management
- **ModelSource Custom Resource** for managing AI model sources (HuggingFace, Ollama, HTTP, S3, Git)
- **Comprehensive RBAC Setup** with admin, editor, and viewer roles for access control
- **Prometheus Metrics Endpoint** for monitoring and observability
- **Health Monitoring** with liveness and readiness probes

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+

## Quick Start

```bash
# Simple installation/upgrade - minimal configuration required!
helm upgrade --install arx-operator-models oci://ghcr.io/ardge-labs/charts/arx-operator-models \
  --namespace arx-system \
  --create-namespace

# Wait for operator to be ready
kubectl wait --for=condition=available deployment -l control-plane=controller-manager -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l control-plane=controller-manager
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults. Just install and go!

### Optional Customizations

```yaml
# Custom resource allocation and scaling
controller:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-operator-models
    tag: "v1.0.0"
  resources:
    limits:
      cpu: 1000m
      memory: 256Mi
    requests:
      cpu: 50m
      memory: 128Mi
```

### Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `controller.replicas` | Number of controller replicas | `1` |
| `controller.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-operator-models` |
| `controller.image.tag` | Container image tag | `"dev"` |
| `controller.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `controller.resources.limits.cpu` | CPU limit | `500m` |
| `controller.resources.limits.memory` | Memory limit | `128Mi` |
| `controller.resources.requests.cpu` | CPU request | `10m` |
| `controller.resources.requests.memory` | Memory request | `64Mi` |
| `service.type` | Service type | `ClusterIP` |
| `service.port` | Service port | `8443` |

## Architecture

### Deployment Flow

```
1. Helm Install
   ├─► CRD Installation
   │   └─► ModelSource CustomResourceDefinition
   │       ├─► Supports: HuggingFace, Ollama, HTTP, S3, Git sources
   │       ├─► Status tracking with download progress
   │       └─► Validation and checksum verification
   │
   ├─► RBAC Setup
   │   ├─► ServiceAccount creation
   │   ├─► ClusterRoles (6 total)
   │   │   ├─► manager-role (core operator permissions)
   │   │   ├─► metrics-auth-role (metrics endpoint auth)
   │   │   ├─► metrics-reader (read-only metrics)
   │   │   ├─► modelsource-admin-role (full ModelSource access)
   │   │   ├─► modelsource-editor-role (create/edit/delete)
   │   │   └─► modelsource-viewer-role (read-only access)
   │   ├─► Role (leader-election)
   │   └─► Bindings (ClusterRoleBinding, RoleBinding)
   │
   └─► Operator Deployment
       ├─► Controller Manager Pod
       ├─► Metrics Service (port 8443)
       └─► Health Probes (8081)
```

### Component Architecture

```
┌─────────────────┐    RBAC     ┌────────────────┐
│ Controller      │◄────────────┤ ServiceAccount │
│ Manager         │             │ & Roles        │
└─────────────────┘             └────────────────┘
         │
         │ manages
         ▼
┌─────────────────┐    exposes  ┌──────────────┐
│ AI Models       │◄────────────┤ Metrics      │
│ Resources       │             │ Service      │
└─────────────────┘             └──────────────┘
```

### Key Components
- **ModelSource CRD**: Custom resource for defining AI model sources with multiple provider support
- **Controller Manager**: Core operator logic for AI model lifecycle management and status tracking
- **RBAC System**: Comprehensive role-based access control with 6 distinct ClusterRoles
  - Admin role for full access
  - Editor role for create/update/delete operations
  - Viewer role for read-only access
- **Metrics Endpoint**: Prometheus-compatible metrics on port 8443
- **Health Probes**: Liveness and readiness checks on port 8081

## Security

### Container Security
- **Non-root execution**: Pod runs with `runAsNonRoot: true`
- **Read-only filesystem**: Container filesystem is read-only
- **Capability dropping**: All unnecessary capabilities removed (`drop: [ALL]`)
- **Security profiles**: Uses `RuntimeDefault` seccomp profile

### RBAC
- **Minimal privileges**: Scoped permissions for ModelSource and Job management
- **ServiceAccount isolation**: Dedicated ServiceAccount with specific bindings
- **Leader election role**: Namespace-scoped for controller coordination
- **Metrics authentication**: Separate roles for metrics access
- **Role-based access**: Three predefined roles for different access levels:
  - Admin: Full access to ModelSource resources
  - Editor: Create, read, update, delete, and watch permissions
  - Viewer: Read-only access to ModelSource resources

## Accessing the Operator

### Metrics Access (Monitoring)
```bash
# Port forward to metrics endpoint
kubectl port-forward -n arx-system svc/<release-name>-metrics 8443:8443

# View Prometheus metrics
curl -k https://localhost:8443/metrics

# View metrics in browser
open https://localhost:8443/metrics
```

### Logs Access (Debugging)
```bash
# View live logs
kubectl logs -n arx-system deployment/<release-name>-controller-manager -f

# View specific container logs
kubectl logs -n arx-system -l control-plane=controller-manager -c manager

# Get recent logs
kubectl logs -n arx-system deployment/<release-name>-controller-manager --tail=100
```

## Monitoring & Observability

### Health Checks
```bash
# Check operator pods
kubectl get pods -n arx-system -l control-plane=controller-manager

# Check operator status
kubectl describe deployment -n arx-system -l control-plane=controller-manager

# View operator logs
kubectl logs -n arx-system deployment/<release-name>-controller-manager
```

### Metrics
Access Prometheus-compatible metrics:

```bash
# Port forward to metrics endpoint
kubectl port-forward -n arx-system svc/<release-name>-metrics 8443:8443

# View metrics
curl -k https://localhost:8443/metrics
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-operator-models oci://ghcr.io/ardge-labs/charts/arx-operator-models

# Upgrade with new values
helm upgrade arx-operator-models oci://ghcr.io/ardge-labs/charts/arx-operator-models \
  --set controller.image.tag=v1.1.0

# Upgrade to specific version (if needed)
helm upgrade arx-operator-models oci://ghcr.io/ardge-labs/charts/arx-operator-models --version 0.2.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall arx-operator-models -n arx-system
```

## Troubleshooting

### Installation Issues

#### Operator Pod Not Starting
```bash
# Check pod status
kubectl describe pod -n arx-system -l control-plane=controller-manager

# View pod logs
kubectl logs -n arx-system -l control-plane=controller-manager

# Check image pull issues
kubectl get events -n arx-system --field-selector reason=Failed
```

#### RBAC Permission Denied
```bash
# Test ServiceAccount permissions
kubectl auth can-i list pods --as=system:serviceaccount:arx-system:<release-name>-controller-manager

# Check ClusterRole bindings
kubectl get clusterrolebinding -o yaml | grep -A10 -B5 arx-operator-models

# Verify ServiceAccount exists
kubectl get serviceaccount -n arx-system
```

### Runtime Issues

#### Metrics Endpoint Not Accessible
```bash
# Check Service status
kubectl get svc -n arx-system <release-name>-metrics

# Test endpoint connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl -k https://<release-name>-metrics.arx-system.svc.cluster.local:8443/metrics

# Check Service endpoints
kubectl get endpoints -n arx-system <release-name>-metrics
```

### Debug Commands

```bash
# Check all operator resources
kubectl get all -n arx-system -l app.kubernetes.io/instance=<release-name>

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Detailed resource inspection
kubectl get clusterrole,clusterrolebinding,serviceaccount -o wide | grep arx-operator-models

# Manual operator restart
kubectl rollout restart deployment -n arx-system <release-name>-controller-manager
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`controller.replicas`**: Number of operator controller replicas (default: 1)
- **`controller.image`**: Container image repository, tag, and pull policy
- **`controller.resources`**: CPU and memory limits/requests for the controller
- **`service`**: Service configuration for metrics endpoint

### Example Values Override

```yaml
# Custom resource allocation
controller:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-operator-models
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 1000m
      memory: 256Mi
    requests:
      cpu: 100m
      memory: 128Mi

service:
  type: NodePort
  port: 9443
```

## License

This project is proprietary software owned by ARDGE Inc. See the [LICENSE](../../LICENSE) file for details.
