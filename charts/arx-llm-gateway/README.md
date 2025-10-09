# ARX LLM Gateway

Gateway service for managing LLM (Large Language Model) requests on the ARX platform.

## Overview

This Helm chart deploys the ARX LLM Gateway providing:
- **LLM Request Management** for unified AI model access
- **Production-ready Deployment** with resource management and health checks
- **Configurable Resources** with sensible defaults
- **Zero-configuration Installation** - just install and go!

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+

## Quick Start

```bash
# Simple installation/upgrade - minimal configuration required!
helm upgrade --install arx-llm-gateway oci://ghcr.io/ardge-labs/charts/arx-llm-gateway \
  --namespace arx-system \
  --create-namespace

# Wait for LLM gateway to be ready
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=arx-llm-gateway -n arx-system --timeout=300s

# Verify installation
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-llm-gateway
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-llm-gateway
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults. Just install and go!

### Optional Customizations

```yaml
# Custom resource allocation and scaling
llmGateway:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-llm-gateway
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
| `llmGateway.replicas` | Number of LLM gateway replicas | `1` |
| `llmGateway.image.repository` | Container image repository | `ghcr.io/ardge-labs/arx-llm-gateway` |
| `llmGateway.image.tag` | Container image tag | `"dev"` |
| `llmGateway.image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `llmGateway.resources.limits.cpu` | CPU limit | `500m` |
| `llmGateway.resources.limits.memory` | Memory limit | `256Mi` |
| `llmGateway.resources.requests.cpu` | CPU request | `100m` |
| `llmGateway.resources.requests.memory` | Memory request | `128Mi` |

## Architecture

### Deployment Flow

```
1. Helm Install
   └─► LLM Gateway Deployment
       ├─► Gateway Application Container
       ├─► Service (ClusterIP on port 80)
       └─► Resource Management & Health Checks
```

### Component Architecture

```
┌─────────────────┐    exposes  ┌──────────────┐
│ LLM Gateway     │◄────────────┤ Service      │
│ Application     │             │ (port 80)    │
└─────────────────┘             └──────────────┘
         │
         │ provides
         ▼
┌─────────────────┐
│ LLM Request     │
│ Management      │
└─────────────────┘
```

### Key Components
- **LLM Gateway Application**: Main application for managing LLM requests
- **Service**: ClusterIP service exposing the application on port 80
- **Resource Management**: Configured resource limits and requests
- **Health Monitoring**: Built-in health check endpoints (configurable)

## Accessing the Gateway

### Service Access
```bash
# Port forward to LLM gateway service
kubectl port-forward -n arx-system svc/arx-llm-gateway-arx-llm-gateway 8080:80

# View gateway in browser
open http://localhost:8080

# Test service connectivity
curl http://localhost:8080/healthz
```

### Logs Access (Debugging)
```bash
# View live logs
kubectl logs -n arx-system deployment/arx-llm-gateway-arx-llm-gateway -f

# View specific container logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# Get recent logs
kubectl logs -n arx-system deployment/arx-llm-gateway-arx-llm-gateway --tail=100
```

## Monitoring & Observability

### Health Checks
```bash
# Check gateway pods
kubectl get pods -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# Check gateway status
kubectl describe deployment -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# View gateway logs
kubectl logs -n arx-system deployment/arx-llm-gateway-arx-llm-gateway
```

### Common Commands
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# Test connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-llm-gateway-arx-llm-gateway.arx-system.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-llm-gateway
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-llm-gateway oci://ghcr.io/ardge-labs/charts/arx-llm-gateway

# Upgrade with new values
helm upgrade arx-llm-gateway oci://ghcr.io/ardge-labs/charts/arx-llm-gateway \
  --set llmGateway.image.tag=v1.1.0

# Upgrade to specific version (if needed)
helm upgrade arx-llm-gateway oci://ghcr.io/ardge-labs/charts/arx-llm-gateway --version 0.2.0
```

## Uninstalling

```bash
# Uninstall the release
helm uninstall arx-llm-gateway
```

## Troubleshooting

### Installation Issues

#### Gateway Pod Not Starting
```bash
# Check pod status
kubectl describe pod -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# View pod logs
kubectl logs -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# Check image pull issues
kubectl get events -n arx-system --field-selector reason=Failed
```

#### Service Connection Issues
```bash
# Check service status
kubectl get svc -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# Test endpoint connectivity
kubectl run debug --rm -it --restart=Never --image=curlimages/curl -- curl http://arx-llm-gateway-arx-llm-gateway.arx-system.svc.cluster.local

# Check service endpoints
kubectl get endpoints -n arx-system -l app.kubernetes.io/name=arx-llm-gateway
```

### Runtime Issues

#### Gateway Not Responding
```bash
# Check gateway status
kubectl describe deployment -n arx-system -l app.kubernetes.io/name=arx-llm-gateway

# View gateway logs
kubectl logs -n arx-system deployment/arx-llm-gateway-arx-llm-gateway -f

# Check gateway events
kubectl get events -n arx-system --field-selector involvedObject.name=arx-llm-gateway-arx-llm-gateway
```

### Debug Commands

```bash
# Check all gateway resources
kubectl get all -n arx-system -l app.kubernetes.io/instance=arx-llm-gateway

# View all events in namespace
kubectl get events -n arx-system --sort-by='.lastTimestamp'

# Manual gateway restart
kubectl rollout restart deployment -n arx-system arx-llm-gateway-arx-llm-gateway
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`llmGateway.replicas`**: Number of gateway replicas (default: 1)
- **`llmGateway.image`**: Container image repository, tag, and pull policy
- **`llmGateway.resources`**: CPU and memory limits/requests for the gateway

### Example Values Override

```yaml
# Custom resource allocation
llmGateway:
  replicas: 2
  image:
    repository: ghcr.io/ardge-labs/arx-llm-gateway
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
