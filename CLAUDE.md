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
- Image registry authentication support
- Web interface via cgit for repository browsing

## Common Development Commands

### Helm Operations
```bash
# Lint a chart (validates syntax and best practices)
helm lint charts/<chart-name>/

# Template rendering for testing (dry-run to see generated manifests)
helm template test charts/<chart-name>/ \
  --set imageRegistry.username=your-username \
  --set imageRegistry.password=your-password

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
# Tools are automatically installed in devcontainer
mise install  # Install all tools defined in .mise.toml
mise trust    # Trust the .mise.toml configuration

# Available tools via mise:
# - helm 3.19.0
# - kubectl 1.34.1
# - kind 0.30.0 (for local Kubernetes clusters)
# - rg 14.1.1 (ripgrep for searching)
# - node 24.8.0
# - delta 0.18.2 (enhanced git diff)
# - uv 0.8.17 (Python package installer)
```

## Chart Architecture

### arx-flux Deployment Flow
1. **Pre-install Hooks** (weight: -10 to -3)
   - Create namespace
   - Generate SSH keys via dedicated Job with RBAC
   - Create image pull secrets if registry auth provided

2. **Main Resources**
   - Git server PVC (`arx-flux-git-data`) - mounts entire `/git` directory
   - Git server Deployment with SSH (port 22) and HTTP (port 80)
   - Git server Service for internal cluster access

3. **Post-install Hooks** (weight: 10-20)
   - Flux bootstrap RBAC setup
   - Flux bootstrap Job that waits for Git server readiness

### Key Configuration Points

#### Values Structure (`values.yaml`)
- `imageRegistry`: Container registry authentication (optional)
- `gitServer`: Git server configuration
  - Image: ghcr.io/ardge-labs/arx-git-server:1.0.1
  - Storage: 1Gi PVC for `/git` (includes repositories and ssh-keys)
  - Resources: Optimized at 100m CPU, 128Mi memory
- `flux`: Flux CLI image (v2.6.4)
- `kubectl`: kubectl image for Jobs (bitnami/kubectl:1.33.4)

#### Security Considerations
- SSH keys auto-generated using ED25519
- Non-root execution (user 1000 for Flux bootstrap)
- Security contexts with dropped capabilities
- RuntimeDefault seccomp profile
- Temporary cluster-admin for bootstrap only

## Testing and Validation

### Chart Validation
```bash
# Validate chart syntax and structure
helm lint charts/arx-flux/

# Dry-run to preview generated manifests
helm template test charts/arx-flux/ --debug

# Validate against schema
helm template test charts/arx-flux/ --validate

# Run unit tests (helm-unittest plugin required)
helm unittest charts/arx-flux/

# Install helm-unittest plugin if not available
helm plugin install https://github.com/helm-unittest/helm-unittest.git
```

### Installation Testing
```bash
# Test installation in Kind cluster (local)
kind create cluster --name test-cluster
helm install test-flux ./charts/arx-flux/ \
  --namespace flux-system \
  --create-namespace \
  --wait --timeout 5m

# Verify installation
kubectl wait --for=condition=complete job -l app.kubernetes.io/component=flux-bootstrap -n flux-system --timeout=300s
kubectl get pods -n flux-system
```

## Troubleshooting Commands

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

## Unit Testing

### Test Structure
Each chart can include unit tests using the helm-unittest framework in the `charts/[chart-name]/tests/` directory:

```bash
charts/arx-flux/tests/
├── flux-bootstrap_test.yaml    # Tests for Flux bootstrap components
├── git-server_test.yaml        # Tests for Git server deployment
└── values_test.yaml            # Tests for values configuration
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

# Run tests with verbose output
helm unittest charts/arx-flux/ -v

# Run specific test file
helm unittest charts/arx-flux/tests/values_test.yaml
```

## Important Notes

- Charts are self-contained with all dependencies included
- The git server PVC now mounts the entire `/git` directory (changed from just `/git/repositories`)
- Bootstrap jobs use Helm hooks for proper sequencing
- All components use appropriate RBAC and security contexts
- SSH keys are stored in `flux-system` secret in the target namespace
- Unit tests are executed automatically in CI/CD pipeline and are optional for development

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
helm install my-release oci://ghcr.io/ardge-labs/charts/arx-flux --version 1.0.0

# Pull chart for inspection
helm pull oci://ghcr.io/ardge-labs/charts/arx-flux --version 1.0.0
```

## User Instructions from .claude/CLAUDE.md

- .mise.toml should not be automatically committed unless in staging
