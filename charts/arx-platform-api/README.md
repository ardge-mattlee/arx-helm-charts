# ARX Platform API

Backend API services for the ARX platform infrastructure.

## Overview

This Helm chart deploys the ARX Platform API application providing:
- **Backend API Services** for ARX platform data management
- **Database Integration** with PostgreSQL and automated schema management
- **GitOps Integration** with comprehensive RBAC for cluster-wide operations
- **Production-ready Deployment** with persistent storage and health checks
- **Configurable Resources** with sensible defaults
- **Zero-configuration Installation** - just install and go!

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+
- PostgreSQL database (for production use)

## Quick Start

```bash
# Simple installation/upgrade - minimal configuration required!
helm upgrade --install arx-platform-api oci://ghcr.io/ardge-labs/charts/arx-platform-api \
  --namespace arx-system \
  --create-namespace

# Wait for platform API to be ready
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=arx-platform-api -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-api
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check API health
kubectl port-forward -n arx-system svc/arx-platform-api-service 8080:8080
curl http://localhost:8080/api/v1/health
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults. Just install and go!

### Optional Customizations

```yaml
# Custom resource allocation and scaling
platformApi:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-platform-api
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 1000m
      memory: 512Mi
    requests:
      cpu: 200m
      memory: 256Mi
  service:
    type: LoadBalancer
    port: 80
  storage:
    size: 5Gi
    storageClassName: "fast-ssd"
```

### Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `platformApi.replicas` | Number of platform API replicas | `1` |
| `platformApi.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-platform-api` |
| `platformApi.image.tag` | Container image tag | `"dev"` |
| `platformApi.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `platformApi.resources.limits.cpu` | CPU limit | `500m` |
| `platformApi.resources.limits.memory` | Memory limit | `256Mi` |
| `platformApi.resources.requests.cpu` | CPU request | `100m` |
| `platformApi.resources.requests.memory` | Memory request | `128Mi` |
| `platformApi.service.type` | Service type | `ClusterIP` |
| `platformApi.service.port` | Service port | `8080` |
| `platformApi.storage.size` | Persistent storage size | `1Gi` |
| `platformApi.storage.storageClassName` | Storage class name | `""` |

## Architecture

### Deployment Flow

```
1. Pre-install
   └─► SSH Key Generation (RBAC + Job)

2. Helm Install
   └─► Platform API Deployment
       ├─► ConfigMap (Environment Variables)
       ├─► Secret (Sensitive Configuration)
       ├─► PVC (Persistent Storage)
       ├─► Init Container (Database Schema Setup)
       ├─► API Container (Main Application)
       ├─► Service (ClusterIP on port 8080)
       └─► RBAC (GitOps Permissions)
```

### Component Architecture

```
┌─────────────────┐    exposes  ┌──────────────┐
│ Platform API    │◄────────────┤ Service      │
│ Application     │             │ (port 8080)  │
└─────────────────┘             └──────────────┘
         │
         │ stores data
         ▼
┌─────────────────┐    uses     ┌──────────────┐
│ Persistent      │◄────────────┤ ConfigMap &  │
│ Volume          │             │ Secret       │
└─────────────────┘             └──────────────┘
         │
         │ managed by
         ▼
┌─────────────────┐    provides ┌──────────────┐
│ GitOps RBAC     │────────────►│ Cluster-wide │
│ Permissions     │             │ Operations   │
└─────────────────┘             └──────────────┘
```

### Key Components
- **Platform API Application**: Main Go application providing REST API services
- **Database Integration**: PostgreSQL connection with automated schema management
- **Init Container**: Database schema initialization and migration
- **Persistent Storage**: File storage for application data
- **ConfigMap/Secret**: Environment configuration (non-sensitive/sensitive)
- **RBAC**: Comprehensive GitOps permissions for cluster operations
- **Health Monitoring**: Built-in health check endpoints

## Accessing the Platform API

### Service Access
```bash
# Port forward to platform API service
kubectl port-forward -n arx-system svc/arx-platform-api-service 8080:8080

# Test API health endpoint
curl http://localhost:8080/api/v1/health

# Access API documentation (if available)
open http://localhost:8080/api/v1/docs
```

### Logs Access (Debugging)
```bash
# View live logs
kubectl logs -n arx-system deployment/arx-platform-api -f

# View specific container logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-api,app.kubernetes.io/component=api-server

# View init container logs (database setup)
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-api -c db-schema-init

# Get recent logs
kubectl logs -n arx-system deployment/arx-platform-api --tail=100
```

## Monitoring & Observability

### Health Checks
```bash
# Check platform API pods
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check platform API status
kubectl describe deployment -n arx-system arx-platform-api

# View platform API logs
kubectl logs -n arx-system deployment/arx-platform-api

# Test health endpoint
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- \
  curl http://arx-platform-api-service.arx-system.svc.cluster.local:8080/api/v1/health
```

### Storage Monitoring
```bash
# Check persistent volume claims
kubectl get pvc -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check storage usage
kubectl describe pvc -n arx-system -l app.kubernetes.io/name=arx-platform-api

# View storage events
kubectl get events -n arx-system --field-selector reason=FailedMount
```

### Common Commands
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Test API connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- \
  curl http://arx-platform-api-service.arx-system.svc.cluster.local:8080/api/v1/health

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check RBAC permissions
kubectl get clusterrole,clusterrolebinding -l app.kubernetes.io/name=arx-platform-api
```

## Database Configuration

The Platform API requires a PostgreSQL database. The chart includes automated database setup:

### Database Connection
The API connects to PostgreSQL using environment variables from ConfigMap/Secret:
- `ARX_DATABASE_HOST`: Database hostname
- `ARX_DATABASE_PORT`: Database port (default: 5432)
- `ARX_DATABASE_USERNAME`: Database username
- `ARX_DATABASE_PASSWORD`: Database password (from Secret)
- `ARX_DATABASE_NAME`: Database name

### Schema Management
An init container automatically:
1. Waits for database availability
2. Creates the `api_default` schema if it doesn't exist
3. Runs database migrations (if configured)

## GitOps Integration

The Platform API includes comprehensive RBAC for GitOps operations:

### Permissions Included
- **Namespace Management**: Create and manage namespaces
- **Resource Management**: Deploy applications, services, configmaps, secrets
- **Flux Integration**: Manage GitOps resources (GitRepository, HelmRelease, Kustomization)
- **Storage Management**: Handle persistent volumes and claims
- **Monitoring**: Access to ServiceMonitor resources

### Service Account
The chart creates a dedicated ServiceAccount with GitOps permissions:
```bash
# Check GitOps service account
kubectl get sa -n arx-system -l app.kubernetes.io/name=arx-platform-api

# View RBAC permissions
kubectl describe clusterrole -l app.kubernetes.io/name=arx-platform-api
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-platform-api oci://ghcr.io/ardge-labs/charts/arx-platform-api

# Upgrade with new values
helm upgrade arx-platform-api oci://ghcr.io/ardge-labs/charts/arx-platform-api \
  --set platformApi.image.tag=v1.1.0

# Upgrade to specific version (if needed)
helm upgrade arx-platform-api oci://ghcr.io/ardge-labs/charts/arx-platform-api --version 0.2.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall arx-platform-api -n arx-system

# Note: Persistent Volume Claims are retained by default
# To also remove storage:
kubectl delete pvc -n arx-system -l app.kubernetes.io/name=arx-platform-api
```

## Troubleshooting

### Installation Issues

#### Platform API Pod Not Starting
```bash
# Check pod status
kubectl describe pod -n arx-system -l app.kubernetes.io/name=arx-platform-api

# View pod logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check init container logs (database setup)
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-platform-api -c db-schema-init

# Check image pull issues
kubectl get events -n arx-system --field-selector reason=Failed
```

#### Database Connection Issues
```bash
# Check database configuration
kubectl get configmap -n arx-system -l app.kubernetes.io/name=arx-platform-api -o yaml
kubectl get secret -n arx-system -l app.kubernetes.io/name=arx-platform-api -o yaml

# Test database connectivity
kubectl run postgres-debug --rm -it --restart=Never --image=postgres:16-alpine -- \
  psql -h <database-host> -U <database-user> -d <database-name> -c "SELECT 1"
```

#### Storage Issues
```bash
# Check PVC status
kubectl get pvc -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check storage class
kubectl get storageclass

# View storage events
kubectl get events -n arx-system --field-selector reason=ProvisioningFailed
```

### Runtime Issues

#### Platform API Not Responding
```bash
# Check platform API status
kubectl describe deployment -n arx-system arx-platform-api

# View platform API logs
kubectl logs -n arx-system deployment/arx-platform-api -f

# Test health endpoint
kubectl port-forward -n arx-system svc/arx-platform-api-service 8080:8080
curl http://localhost:8080/api/v1/health

# Check platform API events
kubectl get events -n arx-system --field-selector involvedObject.name=arx-platform-api
```

#### RBAC Permission Issues
```bash
# Check service account
kubectl get sa -n arx-system -l app.kubernetes.io/name=arx-platform-api

# Check RBAC bindings
kubectl get clusterrolebinding -l app.kubernetes.io/name=arx-platform-api

# Test specific permissions
kubectl auth can-i create namespaces --as=system:serviceaccount:arx-system:arx-platform-api-gitops-deployer
```

### Debug Commands

```bash
# Check all platform API resources
kubectl get all -n arx-system -l app.kubernetes.io/name=arx-platform-api

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Manual platform API restart
kubectl rollout restart deployment -n arx-system arx-platform-api

# Check resource usage
kubectl top pods -n arx-system -l app.kubernetes.io/name=arx-platform-api
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`platformApi.replicas`**: Number of platform API replicas (default: 1)
- **`platformApi.image`**: Container image repository, tag, and pull policy
- **`platformApi.resources`**: CPU and memory limits/requests for the platform API
- **`platformApi.service`**: Service configuration (type, port)
- **`platformApi.storage`**: Persistent storage configuration (size, storageClassName)

### Example Values Override

```yaml
# Production configuration
platformApi:
  replicas: 3
  image:
    repository: ghcr.io/ardge-labs/arx-platform-api
    tag: "v1.0.0"
    pullPolicy: IfNotPresent
  resources:
    limits:
      cpu: 1000m
      memory: 1Gi
    requests:
      cpu: 500m
      memory: 512Mi
  service:
    type: LoadBalancer
    port: 80
  storage:
    size: 10Gi
    storageClassName: "fast-ssd"
```

## License

This project is proprietary software owned by ARDGE Inc. See the [LICENSE](../../LICENSE) file for details.
