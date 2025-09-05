# ARX Helm Charts

Production-ready Helm charts for ARX infrastructure: Flux GitOps, Kubernetes operators, and cloud-native tooling.

## Available Charts

| Chart | Version | Description |
|-------|---------|-------------|
| [arx-flux](./charts/arx-flux/) | 1.0.0 | Flux GitOps controller with integrated internal Git server |

## Quick Start

```bash
# Install a chart from OCI registry
helm install my-release oci://ghcr.io/ardge-labs/arx-helm-charts/<chart-name>
```

## Local Development

```bash
# Clone this repository
git clone https://github.com/ardge-labs/arx-helm-charts.git
cd arx-helm-charts

# Lint charts
helm lint charts/<chart-name>/

# Install from local
helm install my-release ./charts/<chart-name>/
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under a Proprietary License - see the [LICENSE](LICENSE) file for details.
