# ARX Operator Apps

Kubernetes operator for managing applications on the ARX platform.

## Overview

This Helm chart deploys a complete Kubernetes operator solution including:
- **ARX Operator Controller** for Application custom resource management
- **Custom Resource Definitions** (`applications.apps.arx.ardge.com/v1alpha1`)
- **Comprehensive RBAC Setup** with role-based access control
- **Prometheus Metrics Endpoint** for monitoring and observability
- **Health Monitoring** with liveness and readiness probes

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+

## Quick Start

```bash
# Simple installation/upgrade - minimal configuration required!
helm upgrade --install arx-operator-apps oci://ghcr.io/ardge-labs/charts/arx-operator-apps \
  --namespace arx-system \
  --create-namespace

# Wait for operator to be ready
kubectl wait --for=condition=available deployment -l control-plane=controller-manager -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l control-plane=controller-manager
kubectl get crd applications.apps.arx.ardge.com

# Test with a sample Application resource
kubectl apply -f - <<EOF
apiVersion: apps.arx.ardge.com/v1alpha1
kind: Application
metadata:
  name: test-app
  namespace: arx-system
spec:
  foo: "example-value"
EOF

# Check Application status
kubectl get applications -n arx-system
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
    repository: ghcr.io/ardge-labs/arx-operator-apps
    tag: "v1.0.0"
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
| `controller.replicas` | Number of controller replicas | `1` |
| `controller.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-operator-apps` |
| `controller.image.tag` | Container image tag | `"dev"` |
| `controller.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `controller.resources.limits.cpu` | CPU limit | `500m` |
| `controller.resources.limits.memory` | Memory limit | `256Mi` |
| `controller.resources.requests.cpu` | CPU request | `100m` |
| `controller.resources.requests.memory` | Memory request | `128Mi` |

## Architecture

### Deployment Flow

```
1. Helm Install
   ├─► CRD Installation
   │   └─► applications.apps.arx.ardge.com/v1alpha1
   │
   ├─► RBAC Setup
   │   ├─► ServiceAccount creation
   │   ├─► ClusterRoles (admin, editor, viewer, manager)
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
│ Application     │◄────────────┤ Metrics      │
│ Custom Resources│             │ Service      │
└─────────────────┘             └──────────────┘
```

### Key Components
- **Controller Manager**: Core operator logic for Application CRD management
- **Custom Resource Definitions**:
  - `applications.apps.arx.ardge.com/v1alpha1` - Application management resource
  - Provides declarative API for application lifecycle management
- **RBAC System**: Comprehensive role-based access control
- **Metrics Endpoint**: Prometheus-compatible metrics on port 8443
- **Health Probes**: Liveness and readiness checks

## Security

### Container Security
- **Non-root execution**: Pod runs with `runAsNonRoot: true`
- **Read-only filesystem**: Container filesystem is read-only
- **Capability dropping**: All unnecessary capabilities removed (`drop: [ALL]`)
- **Security profiles**: Uses `RuntimeDefault` seccomp profile

### RBAC
- **Minimal privileges**: Scoped permissions for Application CRD management
- **Role separation**: Different roles for admin, editor, and viewer access
- **ServiceAccount isolation**: Dedicated ServiceAccount with specific bindings
- **Comprehensive roles**:
  - Application admin role (full access)
  - Application editor role (CRUD operations)
  - Application viewer role (read-only)
  - Manager role (controller permissions)
  - Metrics auth/reader roles (authentication and access)
- **Leader election role**: Namespace-scoped for controller coordination

## Accessing the Operator

### Metrics Access (Monitoring)
```bash
# Port forward to metrics endpoint
kubectl port-forward -n arx-system svc/arx-operator-apps-arx-operator-apps-metrics 8443:8443

# View Prometheus metrics
curl -k https://localhost:8443/metrics

# View metrics in browser
open https://localhost:8443/metrics
```

### Logs Access (Debugging)
```bash
# View live logs
kubectl logs -n arx-system deployment/arx-operator-apps-arx-operator-apps-controller -f

# View specific container logs
kubectl logs -n arx-system -l control-plane=controller-manager -c manager

# Get recent logs
kubectl logs -n arx-system deployment/arx-operator-apps-arx-operator-apps-controller --tail=100
```

### CRD Access (Management)
```bash
# List all Application resources
kubectl get applications -A

# Describe Application resource
kubectl describe application my-app -n default

# Get Application in YAML format
kubectl get application my-app -n default -o yaml

# Edit Application resource
kubectl edit application my-app -n default
```

## Monitoring & Observability

### Health Checks
```bash
# Check operator pods
kubectl get pods -n arx-system -l control-plane=controller-manager

# Check operator status
kubectl describe deployment -n arx-system -l control-plane=controller-manager

# View operator logs
kubectl logs -n arx-system deployment/arx-operator-apps-arx-operator-apps-controller
```

### Metrics
Access Prometheus-compatible metrics:

```bash
# Port forward to metrics endpoint
kubectl port-forward -n arx-system svc/arx-operator-apps-arx-operator-apps-metrics 8443:8443

# View metrics
curl -k https://localhost:8443/metrics
```

### Common Commands
```bash
# List all Application resources
kubectl get applications -A

# Describe specific Application
kubectl describe application my-app -n default

# Check CRD status
kubectl get crd applications.apps.arx.ardge.com -o yaml
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-operator-apps oci://ghcr.io/ardge-labs/charts/arx-operator-apps

# Upgrade with new values
helm upgrade arx-operator-apps oci://ghcr.io/ardge-labs/charts/arx-operator-apps \
  --set controller.image.tag=v1.1.0

# Upgrade to specific version (if needed)
helm upgrade arx-operator-apps oci://ghcr.io/ardge-labs/charts/arx-operator-apps --version 0.2.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall arx-operator-apps

# Note: CRDs are preserved by default
# To remove CRDs manually:
kubectl delete crd applications.apps.arx.ardge.com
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
kubectl auth can-i create applications --as=system:serviceaccount:arx-system:arx-operator-apps-controller-manager

# Check ClusterRole bindings
kubectl get clusterrolebinding -o yaml | grep -A10 -B5 arx-operator

# Verify ServiceAccount exists
kubectl get serviceaccount -n arx-system
```

#### CRD Installation Failed
```bash
# Check CRD status
kubectl get crd applications.apps.arx.ardge.com -o yaml

# Validate CRD schema
kubectl explain applications.apps.arx.ardge.com

# Check for existing CRDs with same name
kubectl get crd | grep applications
```

### Runtime Issues

#### Application Resources Not Reconciling
```bash
# Check Application status
kubectl describe application my-app -n default

# View controller logs
kubectl logs -n arx-system deployment/arx-operator-apps-arx-operator-apps-controller -f

# Check controller events
kubectl get events -n arx-system --field-selector involvedObject.name=arx-operator-apps-arx-operator-apps-controller
```

#### Metrics Endpoint Not Accessible
```bash
# Check Service status
kubectl get svc -n arx-system arx-operator-apps-arx-operator-apps-metrics

# Test endpoint connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl -k https://arx-operator-apps-arx-operator-apps-metrics.arx-system.svc.cluster.local:8443/metrics

# Check Service endpoints
kubectl get endpoints -n arx-system arx-operator-apps-arx-operator-apps-metrics
```

### Debug Commands

```bash
# Check all operator resources
kubectl get all -n arx-system -l app.kubernetes.io/instance=arx-operator-apps

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Detailed resource inspection
kubectl get crd,clusterrole,clusterrolebinding,serviceaccount -o wide | grep arx-operator

# Manual operator restart
kubectl rollout restart deployment -n arx-system arx-operator-apps-arx-operator-apps-controller
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`controller.replicas`**: Number of operator controller replicas (default: 1)
- **`controller.image`**: Container image repository, tag, and pull policy
- **`controller.resources`**: CPU and memory limits/requests for the controller

### Example Values Override

```yaml
# Custom resource allocation
controller:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-operator-apps
    tag: "v1.0.0"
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
