# ARX Flux

Complete Flux GitOps setup with internal Git server for ARX platform.

## Overview

This Helm chart deploys a complete GitOps solution including:
- **Flux GitOps Controllers** (source-controller, kustomize-controller, helm-controller, notification-controller)
- **Internal Git Server** (`arx-git-server`) with SSH/HTTP access
- **Automatic SSH Key Generation** for secure Git operations
- **Web Interface** for repository browsing via cgit

## Prerequisites

- Kubernetes v1.34+
- Helm 3.19+
- Storage class for Git server persistence (uses default storage class)

## Quick Start

```bash
# Simple installation/upgrade - no configuration required!
helm upgrade --install arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --namespace flux-system \
  --create-namespace

# With HTTP interface enabled (for web-based repository browsing)
helm upgrade --install arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --namespace flux-system \
  --create-namespace \
  --set gitServer.http.enabled=true \
  --set gitServer.http.auth.username=admin \
  --set gitServer.http.auth.password=admin

# Wait for installation to complete
kubectl wait --for=condition=complete job -l app.kubernetes.io/component=flux-bootstrap -n flux-system --timeout=300s

# Check Flux status
flux get all -n flux-system
```

## Configuration

### Zero Configuration Required!

Everything is pre-configured with sensible defaults. Just install and go!

### Optional Customizations

```yaml
# Git server resources (optimized for Flux-only usage)
gitServer:
  resources:
    requests:
      memory: "128Mi"
      cpu: "100m"
    limits:
      memory: "128Mi"
      cpu: "100m"

# Kubectl image version
kubectl:
  image:
    repository: alpine/kubectl
    tag: "1.34.1"
```

## Architecture

### Components Flow

```
1. Helm Install
   ├─► Pre-install Hooks (weight: -10)
   │   └─► Generate SSH keys & Git server config
   │
   ├─► Main Resources
   │   ├─► Git Server PVC
   │   ├─► Git Server Deployment
   │   └─► Git Server Service
   │
   └─► Post-install Hooks (weight: 10)
       ├─► Create Flux bootstrap RBAC
       └─► Run Flux bootstrap Job
```

### Network Architecture

```
┌─────────────────┐    SSH:22     ┌──────────────┐
│   Flux CLI      │◄──────────────┤ Git Server   │
│   (Bootstrap)   │               │ (arx-git)    │
└─────────────────┘               └──────────────┘
                                         │
                                         │ HTTP:80
                                         ▼
                                  ┌──────────────┐
                                  │ Web Interface│
                                  │   (cgit)     │
                                  └──────────────┘
```

## Security

### SSH Keys
- **Always auto-generated**: ED25519 keys automatically created during each installation
- **Zero configuration**: No user input required for SSH key management
- **Unified secrets**: Single `flux-system` secret for both bootstrap and runtime
- **Secure storage**: Keys stored in Kubernetes Secrets with proper permissions

### Container Security
- **Non-root execution**: Flux bootstrap runs as user 1000
- **Capability dropping**: All unnecessary capabilities removed
- **Read-only filesystem**: Where applicable
- **Security profiles**: Uses `RuntimeDefault` seccomp profile

### RBAC
- **Minimal privileges**: Flux bootstrap uses cluster-admin only during setup
- **Temporary access**: Bootstrap ServiceAccount cleaned up after success

## Accessing the Git Server

### SSH Access (Internal)
```bash
# From within cluster
ssh git@<release-name>-git-server.flux-system.svc.cluster.local

# Clone repository
git clone ssh://git@<release-name>-git-server.flux-system.svc.cluster.local/flux-manifests.git
```

### HTTP Access (Debugging)
```bash
# Port forward for local access
kubectl port-forward -n flux-system svc/<release-name>-git-server 8080:80

# Access web interface
open http://localhost:8080

# HTTP Basic Auth
curl -u admin:password http://localhost:8080
```

### External Access (Port Forward)
```bash
# SSH access
kubectl port-forward -n flux-system svc/<release-name>-git-server 2222:22

# Clone via port-forward
git clone ssh://git@localhost:2222/flux-manifests.git
```

## Monitoring & Observability

### Health Checks
```bash
# Check Git Server
kubectl get pods -n flux-system -l app.kubernetes.io/component=git-server

# Check Flux status
kubectl exec -n flux-system deployment/flux-system-source-controller -- flux get all

# View bootstrap logs
kubectl logs -n flux-system jobs/<release-name>-flux-bootstrap
```

### Common Commands
```bash
# Reconcile Flux sources
kubectl exec -n flux-system deployment/flux-system-source-controller -- flux reconcile source git flux-system

# Check Git repository status
kubectl get gitrepository -A

# View Kustomization status
kubectl get kustomization -A
```

## Upgrading

```bash
# Upgrade to latest version
helm upgrade arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --namespace flux-system

# Upgrade with new values
helm upgrade arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --namespace flux-system \
  --set gitServer.resources.requests.memory=256Mi

# Upgrade to specific version
helm upgrade arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --version 1.0.2 \
  --namespace flux-system
```

## Uninstalling

```bash
# Remove the Helm release
helm uninstall arx-flux -n flux-system

# Clean up CRDs (if desired)
kubectl delete crd -l app.kubernetes.io/part-of=flux

# Remove namespace (if desired)
kubectl delete namespace flux-system
```

## Troubleshooting

### Installation Issues

#### SSH Key Generation Failed
```bash
# Check SSH keygen job logs
kubectl logs -n flux-system jobs/<release-name>-ssh-keygen

# Manual secret creation
kubectl create secret generic flux-system \
  --from-file=identity=ssh-private-key \
  --from-file=identity.pub=ssh-private-key.pub \
  -n flux-system
```

#### Git Server Not Ready
```bash
# Check Git Server pod status
kubectl describe pod -n flux-system -l app.kubernetes.io/component=git-server

# Check PVC status
kubectl get pvc -n flux-system

# View Git Server logs
kubectl logs -n flux-system deployment/<release-name>-git-server
```

#### Bootstrap Failed
```bash
# Check bootstrap job logs
kubectl logs -n flux-system jobs/<release-name>-flux-bootstrap

# Manual bootstrap (for debugging)
kubectl run flux-debug --rm -it --restart=Never \
  --image=ghcr.io/fluxcd/flux-cli:v2.6.4 \
  -n flux-system -- bash
```

### Runtime Issues

#### Flux Controllers Not Working
```bash
# Check controller pods
kubectl get pods -n flux-system

# Restart controllers
kubectl rollout restart deployment -n flux-system

# Check controller logs
kubectl logs -n flux-system deployment/source-controller
```

#### Repository Access Issues
```bash
# Check Git repository status
kubectl describe gitrepository flux-system -n flux-system

# Test SSH connectivity
kubectl run ssh-test --rm -it --restart=Never \
  --image=alpine/git \
  --overrides='{"spec":{"containers":[{"name":"ssh-test","image":"alpine/git","command":["sh"],"volumeMounts":[{"name":"ssh-key","mountPath":"/ssh"}]}],"volumes":[{"name":"ssh-key","secret":{"secretName":"flux-system"}}]}}' \
  -n flux-system
```

## Values Reference

See [values.yaml](./values.yaml) for complete configuration options.

### Key Configuration Sections

- **`gitServer`**: Git server image, resources, and storage
- **`flux`**: Flux CLI image and version
- **`kubectl`**: Kubectl image for Jobs

## License

This project is proprietary software owned by ARDGE Inc. See the [LICENSE](../../LICENSE) file for details.
