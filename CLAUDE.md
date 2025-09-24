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
# - claude-code 1.0.119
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

### Key Configuration Points

#### arx-flux Values Structure (`values.yaml`)
- `gitServer`: Git server configuration
  - Image: ghcr.io/ardge-labs/arx-git-server:1.0.1
  - Storage: 1Gi PVC for `/git` (includes repositories and ssh-keys)
  - Resources: Optimized at 100m CPU, 128Mi memory
  - HTTP interface: Optional with basic auth support
- `flux`: Flux CLI image (v2.6.4)
- `kubectl`: kubectl image for Jobs (alpine/kubectl:1.34.1)

#### arx-operator-apps Values Structure (`values.yaml`)
- `controller`: Main operator configuration
  - `replicas`: Number of controller replicas (default: 1)
  - `image`: Container image settings (repository, tag)
  - `resources`: CPU and memory limits/requests
    - Default limits: 500m CPU, 256Mi memory
    - Default requests: 100m CPU, 128Mi memory

#### Security Considerations

**arx-flux:**
- SSH keys auto-generated using ED25519
- Non-root execution (user 1000 for Flux bootstrap)
- Security contexts with dropped capabilities
- RuntimeDefault seccomp profile
- Temporary cluster-admin for bootstrap only

**arx-operator-apps:**
- Non-root execution (runAsNonRoot: true)
- Read-only root filesystem
- All capabilities dropped (drop: [ALL])
- RuntimeDefault seccomp profile
- Minimal RBAC privileges scoped to Application CRD management

## Testing and Validation

### Chart Validation
```bash
# Validate chart syntax and structure
helm lint charts/arx-flux/
helm lint charts/arx-operator-apps/
helm lint charts/arx-platform-core/
helm lint charts/arx-platform-web/

# Dry-run to preview generated manifests
helm template test charts/arx-flux/ --debug
helm template test charts/arx-operator-apps/ --debug
helm template test charts/arx-platform-core/ --debug
helm template test charts/arx-platform-web/ --debug

# Validate against schema
helm template test charts/arx-flux/ --validate
helm template test charts/arx-operator-apps/ --validate
helm template test charts/arx-platform-core/ --validate
helm template test charts/arx-platform-web/ --validate

# Run unit tests (helm-unittest plugin required)
helm unittest charts/arx-flux/
helm unittest charts/arx-operator-apps/
helm unittest charts/arx-platform-core/
helm unittest charts/arx-platform-web/

# Install helm-unittest plugin if not available
helm plugin install https://github.com/helm-unittest/helm-unittest.git
```

### Installation Testing
```bash
# Test installation in Kind cluster (local)
kind create cluster --name test-cluster

# Test arx-flux installation
helm install test-flux ./charts/arx-flux/ \
  --namespace flux-system \
  --create-namespace \
  --wait --timeout 5m

# Verify arx-flux installation
kubectl wait --for=condition=complete job -l app.kubernetes.io/component=flux-bootstrap -n flux-system --timeout=300s
kubectl get pods -n flux-system

# Test arx-operator-apps installation
helm install test-operator ./charts/arx-operator-apps/ \
  --namespace arx-system \
  --create-namespace \
  --wait --timeout 5m

# Verify arx-operator-apps installation
kubectl wait --for=condition=available deployment -l control-plane=controller-manager -n arx-system --timeout=300s
kubectl get pods -n arx-system
kubectl get crd applications.apps.arx.ardge.com

# Test arx-platform-core installation
helm install test-core ./charts/arx-platform-core/ \
  --namespace arx-platform \
  --create-namespace \
  --wait --timeout 5m

# Verify arx-platform-core installation
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=arx-platform-core -n arx-platform --timeout=300s
kubectl get pods -n arx-platform

# Test arx-platform-web installation
helm install test-web ./charts/arx-platform-web/ \
  --namespace arx-platform \
  --create-namespace \
  --wait --timeout 5m

# Verify arx-platform-web installation
kubectl wait --for=condition=available deployment -l app.kubernetes.io/name=arx-platform-web -n arx-platform --timeout=300s
kubectl get pods -n arx-platform
```

## Troubleshooting Commands

### arx-flux Troubleshooting
```bash
# Check SSH keygen job logs
kubectl logs -n flux-system jobs/<release-name>-ssh-keygen

# Check Git server pod status
kubectl describe pod -n flux-system -l app.kubernetes.io/component=git-server

# View Git server logs
kubectl logs -n flux-system deployment/<release-name>-git-server

# Check bootstrap job logs
kubectl logs -n flux-system jobs/<release-name>-flux-bootstrap

# Port forward for Git server debugging
kubectl port-forward -n flux-system svc/<release-name>-git-server 8080:80  # HTTP
kubectl port-forward -n flux-system svc/<release-name>-git-server 2222:22  # SSH
```

### arx-operator-apps Troubleshooting
```bash
# Check operator pod status
kubectl describe pod -n arx-system -l control-plane=controller-manager

# View operator logs
kubectl logs -n arx-system deployment/<release-name>-controller -f

# Check Application resources
kubectl get applications -A
kubectl describe application <app-name> -n <namespace>

# Check CRD status
kubectl get crd applications.apps.arx.ardge.com -o yaml

# Port forward for metrics debugging
kubectl port-forward -n arx-system svc/<release-name>-metrics 8443:8443
```

### arx-platform-core Troubleshooting
```bash
# Check deployment status
kubectl describe deployment -n arx-platform -l app.kubernetes.io/name=arx-platform-core

# View application logs
kubectl logs -n arx-platform deployment/<release-name> -f

# Check service endpoints
kubectl get endpoints -n arx-platform -l app.kubernetes.io/name=arx-platform-core

# Port forward for local testing
kubectl port-forward -n arx-platform svc/<release-name> 8080:8080
```

### arx-platform-web Troubleshooting
```bash
# Check deployment status
kubectl describe deployment -n arx-platform -l app.kubernetes.io/name=arx-platform-web

# View application logs
kubectl logs -n arx-platform deployment/<release-name> -f

# Check service endpoints
kubectl get endpoints -n arx-platform -l app.kubernetes.io/name=arx-platform-web

# Port forward for local testing
kubectl port-forward -n arx-platform svc/<release-name> 8080:80
```

## Unit Testing

### Test Structure
Each chart includes unit tests using the helm-unittest framework in the `charts/[chart-name]/tests/` directory:

```bash
charts/arx-flux/tests/
├── flux-bootstrap_test.yaml    # Tests for Flux bootstrap components
├── git-server_test.yaml        # Tests for Git server deployment
└── values_test.yaml            # Tests for values configuration

charts/arx-operator-apps/tests/
├── basic_test.yaml             # Basic chart functionality tests
├── crd_test.yaml               # CRD installation and validation tests
├── deployment_test.yaml        # Controller deployment tests
└── values_test.yaml            # Values configuration tests

charts/arx-platform-core/tests/
├── basic_test.yaml             # Basic chart functionality tests
├── deployment_test.yaml        # Deployment configuration tests
└── values_test.yaml            # Values configuration tests

charts/arx-platform-web/tests/
├── basic_test.yaml             # Basic chart functionality tests
├── deployment_test.yaml        # Deployment configuration tests
└── values_test.yaml            # Values configuration tests
```

### Writing Tests
Unit tests follow the helm-unittest syntax:
- `suite`: Test suite description
- `templates`: Templates to test
- `tests`: Individual test cases with assertions

Example test structure:
```yaml
suite: test description
templates:
  - template-name.yaml
tests:
  - it: should do something
    set:
      key: value
    asserts:
      - equal:
          path: spec.field
          value: expected
```

### Running Tests
```bash
# Run all unit tests for a chart
helm unittest charts/arx-flux/
helm unittest charts/arx-operator-apps/

# Run tests with verbose output
helm unittest charts/arx-flux/ -v
helm unittest charts/arx-operator-apps/ -v

# Run specific test file
helm unittest charts/arx-flux/tests/values_test.yaml
helm unittest charts/arx-operator-apps/tests/deployment_test.yaml
```

## Important Notes

- Charts are self-contained with all dependencies included
- Both charts use OCI registry for distribution (`oci://ghcr.io/ardge-labs/charts/`)
- Charts follow security best practices with non-root execution and minimal privileges
- All templates include proper RBAC and security contexts
- Prerequisites: Kubernetes v1.34+, Helm 3.19+
- Unit tests are executed automatically in CI/CD pipeline and are optional for development

### Chart-specific Notes

**arx-flux:**
- Git server PVC mounts the entire `/git` directory (includes repositories and ssh-keys)
- Bootstrap jobs use Helm hooks for proper sequencing
- SSH keys are stored in `flux-system` secret in the target namespace

**arx-operator-apps:**
- ServiceAccount naming is auto-generated and not user-configurable
- Metrics service is always enabled on port 8443
- Security contexts and health probes are hardcoded for security best practices

## CI/CD Pipeline

### GitHub Actions Workflows

**New Clean Architecture**: 
- **Chart Validation**: Comprehensive validation (all environments)
- **Release Charts**: Pure publishing logic (assumes validation passed)

#### Chart Validation (`.github/workflows/chart-validation.yaml`)
Comprehensive chart validation across all environments.

**Triggers**:
- Pull requests with changes in `charts/`
- Push to main branch with changes in `charts/`
- Manual workflow dispatch (validates all charts)

**Comprehensive Validation Checks**:
1. **Structure Validation**
   - Chart directory existence
   - Chart.yaml presence and validity
   - Required fields: name, version, description
   - Templates directory existence
   - values.yaml presence

2. **Content Validation**
   - Chart name matches directory name
   - Semantic versioning format (x.y.z)
   - Helm lint compliance
   - Template generation test
   - Resource count validation

3. **Version Management**
   - Semantic versioning validation (x.y.z format)
   - Version format compliance checking

4. **Security & Quality**
   - Trivy security scanning (HIGH/CRITICAL) - optional, non-blocking
   - Optional unit tests (if `charts/[name]/tests/` exists) 
   - Helm best practices compliance

5. **PR Integration**
   - Auto-comments with detailed results
   - Installation instructions
   - Clear pass/fail status

#### Release Charts (`.github/workflows/release-charts.yaml`)
Streamlined chart publishing to GHCR (assumes charts passed validation).

**Triggers**:
- Push to main branch with changes in `charts/`
- Manual workflow dispatch (releases all charts)

**OCI Registry Structure**:
- Registry: `ghcr.io/ardge-labs/charts/`
- Format: `oci://ghcr.io/ardge-labs/charts/[chart-name]:[version]`
- Example: `oci://ghcr.io/ardge-labs/charts/arx-flux:1.0.0`

**Streamlined Features**:
- Registry duplicate check (skips if version exists)
- Fast chart packaging and publishing
- GitHub releases with installation instructions
- Automatic tagging: `[chart-name]-v[version]`
- Parallel processing for multiple charts

### Workflow Behavior Summary

#### Automated Flow:
```
1. Developer creates PR → Chart Validation runs (changed charts only)
2. PR approved and merged → Release Charts runs (changed charts only)  
3. Charts automatically published to GHCR with GitHub releases
```

#### Key Workflow Features:
- **Smart Detection**: Only processes charts that have actually changed
- **Version Protection**: Skips publishing if version already exists in registry  
- **Parallel Processing**: Multiple charts processed simultaneously
- **Rich Feedback**: Detailed PR comments and release notes

### Workflow Usage Examples

#### Manual Validation
```bash
# Via GitHub Actions web interface:
# 1. Go to Actions → Chart Validation → Run workflow
# 2. Click "Run workflow" (validates all charts)
```

#### Manual Release
```bash  
# Via GitHub Actions web interface:
# 1. Go to Actions → Release Charts → Run workflow
# 2. Click "Run workflow" (attempts to release all charts)
```

#### Manual Chart Publishing
```bash
# Package chart locally
helm package charts/arx-flux/

# Login to GHCR
echo $GITHUB_TOKEN | helm registry login ghcr.io --username YOUR_GITHUB_USERNAME --password-stdin

# Push to registry
helm push arx-flux-1.0.0.tgz oci://ghcr.io/ardge-labs/charts
```

### Installing from OCI Registry

```bash
# Install directly from OCI registry
helm install my-release oci://ghcr.io/ardge-labs/charts/arx-flux
helm install my-operator oci://ghcr.io/ardge-labs/charts/arx-operator-apps
helm install my-core oci://ghcr.io/ardge-labs/charts/arx-platform-core
helm install my-web oci://ghcr.io/ardge-labs/charts/arx-platform-web

# Install specific version
helm install my-release oci://ghcr.io/ardge-labs/charts/arx-flux --version 1.0.0
helm install my-operator oci://ghcr.io/ardge-labs/charts/arx-operator-apps --version 0.1.0
helm install my-core oci://ghcr.io/ardge-labs/charts/arx-platform-core --version 0.1.0
helm install my-web oci://ghcr.io/ardge-labs/charts/arx-platform-web --version 0.1.0

# Pull chart for inspection
helm pull oci://ghcr.io/ardge-labs/charts/arx-flux
helm pull oci://ghcr.io/ardge-labs/charts/arx-operator-apps
helm pull oci://ghcr.io/ardge-labs/charts/arx-platform-core
helm pull oci://ghcr.io/ardge-labs/charts/arx-platform-web
```

## User Instructions from .claude/CLAUDE.md

- When writing README.md for Helm charts, prioritize practical, user-focused documentation:
  - Start with clear overview and quick start sections
  - Provide zero-configuration examples that work immediately
  - Include specific troubleshooting commands, not just concepts
  - Focus on production-ready configurations and best practices
  - Avoid lengthy theoretical explanations or development guides
  - Structure: Overview → Quick Start → Configuration → Troubleshooting → Other sections
