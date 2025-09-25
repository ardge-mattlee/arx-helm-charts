# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a Helm charts repository for ARX infrastructure, housing production-ready charts for Flux GitOps, Kubernetes operators, and cloud-native tooling. The repository uses mise for tool management and includes devcontainer support for consistent development environments.

## Available Charts

### arx-flux (charts/arx-flux/)
Complete Flux GitOps controller with integrated internal Git server. Key components:
- Flux bootstrap job for GitOps setup
- Internal Git server deployment (arx-git-server v1.0.1) for private repositories
- Automatic SSH key generation and management
- Web interface via cgit for repository browsing

### arx-operator-apps (charts/arx-operator-apps/)
Kubernetes operator for managing applications on ARX platform. Key components:
- Application custom resource definitions (applications.apps.arx.ardge.com/v1alpha1)
- Controller manager for Application lifecycle management
- Comprehensive RBAC setup with role-based access control
- Prometheus metrics endpoint for monitoring and observability
- Health probes for liveness and readiness checks

### arx-platform-core (charts/arx-platform-core/)
Core backend service for ARX platform. Key components:
- Simple deployment with configurable replicas
- Service exposing HTTP endpoint on port 8080
- Resource-efficient with minimal CPU/memory requirements
- Container image: ghcr.io/ardge-labs/arx-platform-core

### arx-platform-web (charts/arx-platform-web/)
Frontend web application for ARX platform. Key components:
- Simple deployment with configurable replicas
- Service exposing HTTP endpoint on port 80
- Lightweight resource allocation optimized for web serving
- Container image: ghcr.io/ardge-labs/arx-platform-web

### arx-operator-models (charts/arx-operator-models/)
Kubernetes operator for managing AI models on ARX platform. Key components:
- AI model custom resource definitions and lifecycle management
- Controller manager for AI model deployment and scaling
- Comprehensive RBAC setup with role-based access control
- Prometheus metrics endpoint for monitoring and observability
- Health probes for liveness and readiness checks

### arx-operator-device (charts/arx-operator-device/)
Kubernetes operator for managing compute devices (GPU, NPU, TPU, FPGA) on ARX platform. Key components:
- Device resource management and scheduling
- Controller manager for compute device lifecycle
- Comprehensive RBAC setup with role-based access control
- Prometheus metrics endpoint on port 8443
- Health probes for liveness and readiness checks

## High-Level Architecture

### Repository Structure
This monorepo contains multiple Helm charts organized by functionality:
- **GitOps Infrastructure**: `arx-flux` provides the foundation for GitOps workflows
- **Operators**: `arx-operator-apps`, `arx-operator-models`, `arx-operator-device` manage custom resources
- **Platform Services**: `arx-platform-core`, `arx-platform-web` provide user-facing applications

### Chart Dependencies and Interactions
- Charts are independent and can be deployed separately
- Common pattern: Operators create CRDs that platform services may consume
- All operators follow similar RBAC and deployment patterns for consistency
- Charts use OCI registry for distribution (`ghcr.io/ardge-labs/charts/`)

### Testing Strategy
Every chart includes three standard test files:
- `basic_test.yaml`: Validates chart renders with default values
- `deployment_test.yaml`: Tests deployment-specific configurations
- `values_test.yaml`: Validates custom value overrides

## Common Development Commands

### Helm Operations
```bash
# Lint a chart (validates syntax and best practices)
helm lint charts/<chart-name>/

# Template rendering for testing (dry-run to see generated manifests)
helm template test charts/<chart-name>/

# Install locally for development
helm install <release-name> ./charts/<chart-name>/ \
  --namespace <namespace> \
  --create-namespace

# Upgrade existing release
helm upgrade <release-name> ./charts/<chart-name>/ \
  --namespace <namespace>

# Package chart for distribution
helm package charts/<chart-name>/
```

### Flux-specific Commands (when arx-flux is deployed)
```bash
# Check Flux status
flux get all -n flux-system

# Reconcile Flux sources
flux reconcile source git flux-system -n flux-system

# Check Git repository status  
kubectl get gitrepository -A

# View Kustomization status
kubectl get kustomization -A
```

### Development Environment
```bash
# The repository uses mise for tool management
# Configuration is in .devcontainer/mise.toml (automatically used in devcontainer)
mise install  # Install all tools defined in mise.toml

# Available tools via mise (from .devcontainer/mise.toml):
# - helm 3.19.0
# - kubectl 1.34.1
# - kind 0.30.0 (for local Kubernetes clusters)
# - flux2 2.6.4 (Flux CLI for GitOps)
# - rg 14.1.1 (ripgrep for searching)
# - node 24.8.0
# - delta 0.18.2 (enhanced git diff)
# - uv 0.8.18 (Python package installer)
# - nerdctl 2.1.4 (Docker-compatible container CLI)
# - ansible 12.0.0
# - pipx 1.7.1
# - python 3.13.7
# - claude-code 1.0.124
```

## Chart Architecture

### arx-flux Deployment Flow
1. **Pre-install Hooks** (weight: -10)
   - Generate SSH keys via dedicated Job with RBAC

2. **Main Resources**
   - Git server PVC (`arx-flux-git-data`) - mounts entire `/git` directory
   - Git server Deployment with SSH (port 22) and HTTP (port 80)
   - Git server Service for internal cluster access

3. **Post-install Hooks** (weight: 10)
   - Flux bootstrap RBAC setup
   - Flux bootstrap Job that waits for Git server readiness

### arx-operator-apps Deployment Flow
1. **CRD Installation**
   - applications.apps.arx.ardge.com/v1alpha1 custom resource definition

2. **RBAC Setup**
   - ServiceAccount creation with unique naming
   - ClusterRoles for different access levels (admin, editor, viewer, manager)
   - Role for leader election (namespace-scoped)
   - Appropriate bindings for permissions

3. **Operator Deployment**
   - Controller Manager Pod with security contexts
   - Metrics Service on port 8443
   - Health probes on port 8081

### arx-operator-models Deployment Flow
1. **RBAC Setup**
   - ServiceAccount creation with unique naming
   - ClusterRoles for manager, metrics-auth, and metrics-reader access levels
   - Role for leader election (namespace-scoped)
   - Appropriate ClusterRoleBinding and RoleBinding for permissions

2. **Operator Deployment**
   - Controller Manager Pod with security contexts
   - Metrics Service on port 8443
   - Health probes on port 8081

### arx-operator-device Deployment Flow
1. **RBAC Setup**
   - ServiceAccount creation with unique naming
   - ClusterRoles for manager, metrics-auth, and metrics-reader access levels
   - Role for leader election (namespace-scoped)
   - Appropriate ClusterRoleBinding and RoleBinding for permissions

2. **Operator Deployment**
   - Controller Manager Pod with security contexts
   - Metrics Service on port 8443
   - Health probes on port 8081

### Key Configuration & Security

All charts follow security best practices:
- Non-root execution with read-only filesystem
- Minimal RBAC privileges
- Security contexts with dropped capabilities

**Chart-specific notes:**
- **arx-flux**: Auto-generates SSH keys, temporary cluster-admin for bootstrap
- **Operators**: Metrics on port 8443, auto-generated ServiceAccount names
- **Platform apps**: Simple deployments with configurable replicas

## Testing and Validation

### Chart Validation
```bash
# Validate all charts (replace <chart-name> with specific chart)
helm lint charts/<chart-name>/
helm template test charts/<chart-name>/ --debug
helm template test charts/<chart-name>/ --validate
helm unittest charts/<chart-name>/

# Install helm-unittest plugin if needed
helm plugin install https://github.com/helm-unittest/helm-unittest.git

# Run all chart tests
for chart in charts/*/; do echo "Testing $(basename $chart)..."; helm unittest "$chart"; done

# Validate values.schema.json against values.yaml
python3 -c "import json, yaml, jsonschema; schema = json.load(open('charts/<chart-name>/values.schema.json')); values = yaml.safe_load(open('charts/<chart-name>/values.yaml')); jsonschema.validate(values, schema); print('Schema validation passed')"

# Available charts: arx-flux, arx-operator-apps, arx-operator-models, arx-operator-device, arx-platform-core, arx-platform-web
```

### Installation Testing
```bash
# Create local test cluster
kind create cluster --name test-cluster

# Generic installation pattern
helm install <release-name> ./charts/<chart-name>/ \
  --namespace <namespace> \
  --create-namespace \
  --wait --timeout 5m

# Chart-specific namespaces:
# - arx-flux: flux-system
# - arx-operator-apps: arx-system
# - arx-operator-models: arx-system
# - arx-operator-device: arx-system
# - arx-platform-core: arx-platform
# - arx-platform-web: arx-platform
```

## Troubleshooting

### Common Commands
```bash
# Check pod status
kubectl describe pod -n <namespace> -l <selector>
kubectl get pods -n <namespace>

# View logs
kubectl logs -n <namespace> deployment/<release-name> -f

# Port forwarding
kubectl port-forward -n <namespace> svc/<service-name> <local-port>:<service-port>
```

### Chart-specific Troubleshooting

**arx-flux (namespace: flux-system)**
```bash
# Check Git server: kubectl logs -n flux-system deployment/<release-name>-git-server
# Bootstrap logs: kubectl logs -n flux-system jobs/<release-name>-flux-bootstrap
# Port forward: kubectl port-forward -n flux-system svc/<release-name>-git-server 8080:80
```

**Operators (arx-operator-apps, arx-operator-models, arx-operator-device: arx-system)**
```bash
# Operator logs: kubectl logs -n <namespace> deployment/<release-name>-controller-manager -f
# Metrics: kubectl port-forward -n <namespace> svc/<release-name>-metrics 8443:8443
```

**Platform Apps (arx-platform-*: arx-platform)**
```bash
# Platform core: kubectl port-forward -n arx-platform svc/<release-name> 8080:8080
# Platform web: kubectl port-forward -n arx-platform svc/<release-name> 8080:80
```

## Unit Testing

All charts include helm-unittest tests in `charts/<chart-name>/tests/` with standard test files:
- `basic_test.yaml` - Basic functionality
- `deployment_test.yaml` - Deployment configuration
- `values_test.yaml` - Values validation

```bash
# Run tests for a single chart
helm unittest charts/<chart-name>/
helm unittest charts/<chart-name>/ -v  # verbose output

# Run specific test file
helm unittest charts/<chart-name>/tests/<test-file>.yaml

# Run tests for all charts
for chart in charts/*/; do
  echo "Testing $(basename $chart)..."
  helm unittest "$chart" || exit 1
done
```

## Prerequisites & Notes

- **Kubernetes v1.34+, Helm 3.19+**
- Charts are self-contained and use OCI registry: `oci://ghcr.io/ardge-labs/charts/`
- All charts follow security best practices with proper RBAC

## CI/CD Pipeline

Two main workflows in `.github/workflows/`:
- **chart-validation.yaml**: Runs on PRs and pushes to validate charts
  - Detects changed charts automatically
  - Runs helm lint, template validation, unit tests
  - Checks version consistency and schema validation
  - Posts validation results as PR comments
- **release-charts.yaml**: Publishes charts to OCI registry
  - Triggers on pushes to main branch
  - Packages and publishes charts to `ghcr.io/ardge-labs/charts/`
  - Handles version management automatically

### OCI Registry
Registry: `oci://ghcr.io/ardge-labs/charts/<chart-name>`

```bash
# Install from registry
helm install <release-name> oci://ghcr.io/ardge-labs/charts/<chart-name>
helm install <release-name> oci://ghcr.io/ardge-labs/charts/<chart-name> --version <version>

# Manual publishing
helm package charts/<chart-name>/
echo $GITHUB_TOKEN | helm registry login ghcr.io --username <username> --password-stdin
helm push <chart-name>-<version>.tgz oci://ghcr.io/ardge-labs/charts
```

## User Instructions from .claude/CLAUDE.md

- When writing README.md for Helm charts, prioritize practical, user-focused documentation:
  - Start with clear overview and quick start sections
  - Provide zero-configuration examples that work immediately
  - Include specific troubleshooting commands, not just concepts
  - Focus on production-ready configurations and best practices
  - Avoid lengthy theoretical explanations or development guides
  - Structure: Overview → Quick Start → Configuration → Troubleshooting → Other sections
