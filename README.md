# ARX Helm Charts

*[English](README.md) | [繁體中文](README.zh-TW.md)*

Production-ready Helm charts for ARX infrastructure: Flux GitOps, Kubernetes operators, and cloud-native tooling.

## Available Charts

| Chart | Version | Description |
|-------|---------|-------------|
| [arx-app-argent](./charts/arx-app-argent/) | 0.1.0 | AI Knowledge Management Agent - Complete RAG system with R2R and management interface |
| [arx-flux](./charts/arx-flux/) | 1.0.2 | Flux GitOps controller with integrated internal Git server |
| [arx-llm-gateway](./charts/arx-llm-gateway/) | 0.1.0 | LLM Gateway for managing Large Language Model requests on ARX platform |
| [arx-operator-apps](./charts/arx-operator-apps/) | 0.1.0 | Kubernetes operator for managing applications on ARX platform |
| [arx-operator-models](./charts/arx-operator-models/) | 0.2.0 | Kubernetes operator for managing AI models on ARX platform |
| [arx-operator-device](./charts/arx-operator-device/) | 0.1.0 | Kubernetes operator for managing compute devices (GPU, NPU, TPU, FPGA) on ARX platform |
| [arx-platform-api](./charts/arx-platform-api/) | 0.1.0 | Backend API services for the ARX platform infrastructure |
| [arx-platform-core](./charts/arx-platform-core/) | 0.1.0 | Core application services for the ARX platform infrastructure |
| [arx-platform-web](./charts/arx-platform-web/) | 0.1.0 | Static web frontend for the ARX platform user interface |
| [arx-sandbox](./charts/arx-sandbox/) | 0.2.0 | Portainer sandbox environment with Docker-in-Docker for isolated container development |

### Chart Features

#### arx-app-argent
- ✅ **Complete RAG System**: Full-featured Retrieval-Augmented Generation platform
- ✅ **R2R Integration**: SciPhi R2R engine for document processing and retrieval
- ✅ **Vector Database**: PostgreSQL with pgvector extension
- ✅ **Management Interface**: Backend API for knowledge base management
- ✅ **Web Dashboard**: User-friendly interface for R2R and content management
- ✅ **Production Ready**: Health checks, persistent storage, and resource management

#### arx-flux
- ✅ **Complete GitOps Setup**: Flux controllers with integrated internal Git server
- ✅ **Zero Configuration**: SSH keys and secrets auto-generated
- ✅ **Production Ready**: Security contexts, RBAC, and resource limits
- ✅ **Web Interface**: Built-in cgit for repository browsing

#### arx-llm-gateway
- ✅ **LLM Request Management**: Gateway for unified AI model access
- ✅ **Production-ready Deployment**: Resource management and health checks
- ✅ **Zero Configuration**: Sensible defaults for immediate deployment
- ✅ **Configurable Resources**: Customizable CPU and memory allocation

#### arx-operator-apps
- ✅ **Kubernetes Operator**: Complete operator for Application custom resource management
- ✅ **Custom Resource Definitions**: `applications.apps.arx.ardge.com/v1alpha1`
- ✅ **Comprehensive RBAC**: Role-based access control with multiple permission levels
- ✅ **Prometheus Metrics**: Built-in metrics endpoint for monitoring
- ✅ **Health Monitoring**: Liveness and readiness probes

#### arx-operator-models
- ✅ **AI Model Operator**: Kubernetes operator for AI model lifecycle management
- ✅ **ModelSource CRD**: Custom resource for managing AI models from multiple sources (HuggingFace, Ollama, HTTP, S3, Git)
- ✅ **Comprehensive RBAC**: Admin, editor, and viewer roles for fine-grained access control
- ✅ **Prometheus Metrics**: Built-in metrics endpoint on port 8443
- ✅ **Production Security**: Non-root execution with minimal privileges

#### arx-operator-device
- ✅ **Device Operator**: Kubernetes operator for compute device management (GPU, NPU, TPU, FPGA)
- ✅ **Resource Management**: Efficient allocation and scheduling of compute devices
- ✅ **Comprehensive RBAC**: Secure role-based access control
- ✅ **Prometheus Metrics**: Built-in metrics endpoint on port 8443
- ✅ **Production Security**: Non-root execution with minimal privileges

#### arx-platform-core
- ✅ **Core Platform Services**: Essential ARX infrastructure management
- ✅ **Production-ready Deployment**: Resource management and health checks
- ✅ **Zero Configuration**: Sensible defaults for immediate deployment
- ✅ **Configurable Resources**: Customizable CPU and memory allocation

#### arx-platform-api
- ✅ **Backend API Services**: REST API for ARX platform data management
- ✅ **Database Integration**: PostgreSQL connection with automated schema management
- ✅ **GitOps Integration**: Flux-based declarative deployment for applications and AI models
- ✅ **Persistent Storage**: File storage for application data
- ✅ **Zero Configuration**: Sensible defaults for immediate deployment

#### arx-platform-web
- ✅ **Static Web Frontend**: User interface for ARX platform
- ✅ **Lightweight Deployment**: Optimized for static content serving
- ✅ **Minimal Resources**: Efficient resource usage for web servers
- ✅ **Production Ready**: Security contexts and health monitoring

#### arx-sandbox
- ✅ **Docker-in-Docker**: Privileged DIND (docker:28.5.1-dind) for full container management
- ✅ **Portainer UI**: Non-privileged container (portainer-ce:2.33.3-alpine) with uid=1000
- ✅ **Storage**: 50Gi for Docker images/containers, 1Gi for Portainer configuration
- ✅ **Resources**: 4Gi memory + 2000m CPU (DIND), 512Mi memory + 500m CPU (Portainer)
- ⚠️  **Trusted Environments Only**: Single-tenant development use only, not for production or multi-tenant

### All Charts Include
- ✅ **Comprehensive Testing**: Unit tests with helm-unittest framework
- ✅ **CI/CD Ready**: Automated validation and security scanning
- ✅ **Security Best Practices**: Non-root execution, minimal privileges
- ✅ **Schema Validation**: JSON schema validation for values

## Quick Start

```bash
# Install or upgrade a chart from OCI registry
helm upgrade --install my-release oci://ghcr.io/ardge-labs/charts/<chart-name>

# Example: Install/upgrade arx-app-argent
helm upgrade --install arx-app-argent oci://ghcr.io/ardge-labs/charts/arx-app-argent \
  --namespace arx-apps \
  --create-namespace \
  --set r2r.env.openaiApiKey="your-openai-api-key"

# Example: Install/upgrade arx-flux
helm upgrade --install arx-flux oci://ghcr.io/ardge-labs/charts/arx-flux \
  --version 1.0.2 \
  --namespace flux-system \
  --create-namespace

# Example: Install/upgrade arx-llm-gateway
helm upgrade --install arx-llm-gateway oci://ghcr.io/ardge-labs/charts/arx-llm-gateway \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-operator-apps
helm upgrade --install arx-operator-apps oci://ghcr.io/ardge-labs/charts/arx-operator-apps \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-operator-models
helm upgrade --install arx-operator-models oci://ghcr.io/ardge-labs/charts/arx-operator-models \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-operator-device
helm upgrade --install arx-operator-device oci://ghcr.io/ardge-labs/charts/arx-operator-device \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-platform-api
helm upgrade --install arx-platform-api oci://ghcr.io/ardge-labs/charts/arx-platform-api \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-platform-core
helm upgrade --install arx-platform-core oci://ghcr.io/ardge-labs/charts/arx-platform-core \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-platform-web
helm upgrade --install arx-platform-web oci://ghcr.io/ardge-labs/charts/arx-platform-web \
  --namespace arx-system \
  --create-namespace

# Example: Install/upgrade arx-sandbox (⚠️  trusted environments only)
helm upgrade --install arx-sandbox oci://ghcr.io/ardge-labs/charts/arx-sandbox \
  --namespace arx-sandbox \
  --create-namespace
```

## Local Development

```bash
# Clone this repository
git clone https://github.com/ardge-labs/arx-helm-charts.git
cd arx-helm-charts

# Install tools via mise
mise install

# Lint charts
helm lint charts/<chart-name>/

# Run unit tests (install plugin if needed)
helm plugin install https://github.com/helm-unittest/helm-unittest.git
helm unittest charts/<chart-name>/

# Test chart templating
helm template test charts/<chart-name>/ --debug

# Install/upgrade from local
helm upgrade --install my-release ./charts/<chart-name>/ \
  --namespace <namespace> \
  --create-namespace
```

## CI/CD Pipeline

This repository uses GitHub Actions for automated chart validation and publishing:

- **Chart Validation**: Comprehensive validation including structure, syntax, unit tests, and security scanning
- **Release Charts**: Automatically publishes validated charts to GHCR when changes are merged

### Manual Workflows

```bash
# Trigger validation manually
# Go to Actions → Chart Validation → Run workflow

# Trigger release manually  
# Go to Actions → Release Charts → Run workflow
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Update chart version in `Chart.yaml` if needed
4. Commit your changes (`git commit -m 'Add amazing feature'`)
5. Push to the branch (`git push origin feature/amazing-feature`)
6. Open a Pull Request (triggers automatic validation)

## Using with Flux

Install charts via Flux GitOps:

```yaml
apiVersion: source.toolkit.fluxcd.io/v1beta2
kind: HelmRepository
metadata:
  name: ardge-charts
  namespace: flux-system
spec:
  type: oci
  url: oci://ghcr.io/ardge-labs/charts
  interval: 5m
---
apiVersion: helm.toolkit.fluxcd.io/v2beta1
kind: HelmRelease
metadata:
  name: arx-flux
  namespace: flux-system
spec:
  interval: 5m
  chart:
    spec:
      chart: arx-flux
      version: 1.0.2
      sourceRef:
        kind: HelmRepository
        name: ardge-charts
```

## License

This project is licensed under a Proprietary License - see the [LICENSE](LICENSE) file for details.
