# ARX Helm Charts

*[English](README.md) | [繁體中文](README.zh-TW.md)*

Production-ready Helm charts for ARX infrastructure: Flux GitOps, Kubernetes operators, and cloud-native tooling.

## Available Charts

| Chart | Version | Description |
|-------|---------|-------------|
| [arx-flux](./charts/arx-flux/) | 1.0.0 | Flux GitOps controller with integrated internal Git server |

### arx-flux Features

- ✅ **Complete GitOps Setup**: Flux controllers with integrated internal Git server
- ✅ **Zero Configuration**: SSH keys and secrets auto-generated
- ✅ **Production Ready**: Security contexts, RBAC, and resource limits
- ✅ **Web Interface**: Built-in cgit for repository browsing
- ✅ **Comprehensive Testing**: Unit tests with helm-unittest framework
- ✅ **CI/CD Ready**: Automated validation and security scanning

## Quick Start

```bash
# Install a chart from OCI registry
helm install my-release oci://ghcr.io/ardge-labs/charts/<chart-name>

# Example: Install arx-flux
helm install my-gitops oci://ghcr.io/ardge-labs/charts/arx-flux \
  --version 1.0.0 \
  --namespace flux-system \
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

# Install from local
helm install my-release ./charts/<chart-name>/ \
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
      version: 1.0.0
      sourceRef:
        kind: HelmRepository
        name: ardge-charts
```

## License

This project is licensed under a Proprietary License - see the [LICENSE](LICENSE) file for details.
