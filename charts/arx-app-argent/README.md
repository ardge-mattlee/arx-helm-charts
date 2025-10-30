# Argent AI Knowledge Management Agent Helm Chart

This Helm chart deploys Argent (AI Knowledge Management Agent), a complete RAG (Retrieval-Augmented Generation) system with R2R engine and management interface.

## Overview

Argent provides:
- ✅ **Complete RAG System**: Full-featured Retrieval-Augmented Generation platform
- ✅ **R2R Integration**: SciPhi R2R engine for document processing and retrieval
- ✅ **Vector Database**: PostgreSQL with pgvector extension
- ✅ **Management Interface**: Backend API for knowledge base management
- ✅ **Web Dashboard**: User-friendly interface for R2R and content management
- ✅ **Production Ready**: Health checks, persistent storage, and resource management

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+
- PV provisioner support in the underlying infrastructure (for persistent storage)
- OpenAI API key (required for R2R service)

## Installation

### Quick Start

```bash
# Install with default values (using NodePort for web access)
helm install argent ./arx-app-argent \
  --namespace arx-apps \
  --create-namespace \
  --set r2r.env.openaiApiKey="your-openai-api-key"
```

### Using a values file

Create a `my-values.yaml` file:

```yaml
# Database configuration
postgres:
  config:
    password: "your-secure-password"
  storage:
    size: 20Gi

# R2R configuration
r2r:
  env:
    openaiApiKey: "your-openai-api-key"
    postgresPassword: "your-secure-password"

# KMAgent Management configuration
kmagentMgt:
  env:
    databasePassword: "your-secure-password"

# Web service configuration (NodePort for external access)
web:
  service:
    type: NodePort
    nodePort: 30800
```

Install with custom values:

```bash
helm install argent ./arx-app-argent \
  --namespace arx-apps \
  --create-namespace \
  --values my-values.yaml
```

## Configuration

### Key Configuration Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `postgres.config.password` | PostgreSQL password | `postgres` |
| `postgres.storage.size` | PostgreSQL storage size | `10Gi` |
| `r2r.env.openaiApiKey` | OpenAI API key (required) | `""` |
| `web.service.type` | Web service type (NodePort/ClusterIP) | `NodePort` |
| `web.service.nodePort` | NodePort for HTTP access | `30800` |

### All Configuration Options

See [values.yaml](values.yaml) for all available configuration options.

## Accessing the Application

### NodePort Access (Default)

After installation, get the node IP:

```bash
kubectl get nodes -o wide
```

Access the application:
- URL: `http://<node-ip>:30800`

### Default Credentials

- Email: `admin@example.com`
- Password: `change_me_immediately`

**⚠️ IMPORTANT**: Change the default password immediately after first login!

## Uninstallation

```bash
helm uninstall argent --namespace arx-apps
```

To also delete the persistent volumes:

```bash
kubectl delete pvc -n arx-apps -l app.kubernetes.io/instance=argent
```

## Architecture

The chart deploys the following components:

1. **PostgreSQL** (StatefulSet): Vector database with pgvector extension
2. **R2R** (Deployment): SciPhi R2R engine for RAG processing
3. **KMAgent-Mgt** (Deployment): Management API service
4. **R2R Dashboard** (Deployment): Web-based R2R management interface
5. **Web** (Deployment): Nginx-based web frontend

### Service Dependencies

```
Web (Nginx) ──┬──> KMAgent-Mgt ──┬──> PostgreSQL
              │                   │
              └──> R2R Dashboard  └──> R2R ──> PostgreSQL
```

## Troubleshooting

### Check pod status

```bash
kubectl get pods -n arx-apps -l app.kubernetes.io/instance=argent
```

### View logs

```bash
# PostgreSQL
kubectl logs -n arx-apps -l app.kubernetes.io/component=postgres

# R2R
kubectl logs -n arx-apps -l app.kubernetes.io/component=r2r

# KMAgent-Mgt
kubectl logs -n arx-apps -l app.kubernetes.io/component=kmagent-mgt

# Web
kubectl logs -n arx-apps -l app.kubernetes.io/component=web
```

### Common Issues

#### R2R service not starting

Ensure OpenAI API key is set:

```bash
kubectl get secret argent-r2r-secret -n arx-apps -o yaml
```

Update if needed:

```bash
kubectl create secret generic argent-r2r-secret \
  --from-literal=OPENAI_API_KEY=your-api-key \
  --from-literal=R2R_POSTGRES_USER=postgres \
  --from-literal=R2R_POSTGRES_PASSWORD=postgres \
  --dry-run=client -o yaml | kubectl apply -f -
```

#### KMAgent-Mgt requires SYS_ADMIN capability

The KMAgent-Mgt service requires `SYS_ADMIN` capability for SMB/CIFS mount operations. This is configured in the deployment but may require cluster administrator permissions.

## Security Considerations

1. **Change default passwords**: Always change default passwords in production
2. **Use secrets management**: Consider using external secrets management (e.g., Vault)
3. **Network policies**: Implement network policies to restrict traffic
4. **RBAC**: Configure appropriate RBAC for service accounts
5. **SYS_ADMIN capability**: The kmagent-mgt container requires SYS_ADMIN for SMB mounting

## License

This project is licensed under a Proprietary License.

## Support

For issues and questions:
- GitHub Issues: https://github.com/ardge-labs/arx-helm-charts/issues
- Email: support@ardge.com
