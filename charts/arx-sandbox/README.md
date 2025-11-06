# ARX Sandbox

Helm chart for deploying Portainer with Docker-in-Docker (DIND) in Kubernetes for container management in isolated, trusted development and testing environments.

**⚠️ CRITICAL SECURITY WARNING**: This chart is designed for **trusted environments only**. It deploys privileged DIND containers and is NOT suitable for production clusters or multi-tenant environments.

- [Overview](#overview)
- [Security Considerations](#security-considerations)
- [Architecture](#architecture)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Security Best Practices](#security-best-practices)
- [Troubleshooting](#troubleshooting)

## Overview

This chart deploys:
- **Portainer**: Container management UI (portainer/portainer-ce:2.33.3-alpine)
- **Docker-in-Docker (DIND)**: Docker daemon in privileged mode (docker:28.5.1-dind)
- **Docker Socket**: Portainer communicates with DIND via shared /var/run/docker.sock (emptyDir)
- **Persistent Storage**:
  - DIND: 50Gi for Docker images and containers
  - Portainer: 1Gi for configuration and database
- **Resource Limits**: Prevents resource exhaustion

### Use Cases

✅ **Suitable For:**
- Development environments
- Internal company clusters
- Small trusted teams
- Learning Kubernetes and Docker
- Local testing with kind/minikube

❌ **NOT Suitable For:**
- Production clusters
- Multi-tenant environments
- Untrusted users with access
- Regulated environments (PCI-DSS, HIPAA, SOC2)
- Public internet access

## Security Considerations

### ⚠️ Key Security Features

**DIND Container (Privileged Mode)**
- `securityContext: privileged: true` - Full Linux capabilities for Docker daemon
- Overlay2 storage driver for efficient image storage
- Health checks monitor daemon and readiness
- Pod isolation prevents direct host access
- Resource limits (1Gi memory, 1000m CPU max) prevent exhaustion

**Portainer Container (Non-Privileged)**
- `allowPrivilegeEscalation: false` - Prevents privilege escalation
- `capabilities.drop: ALL` - All capabilities dropped by default
- Can only access Docker via socket (cannot escalate privileges)
- Communicates with DIND through shared docker.sock

**Resource Limits**
- DIND: 256Mi request / 4Gi limit (memory), 250m request / 2000m limit (CPU)
- Portainer: 256Mi request / 512Mi limit (memory), 250m request / 500m limit (CPU)
- Prevents resource exhaustion and node DoS

**Current Limitations** (Not yet implemented)
- ⚠️ NetworkPolicy not yet implemented - all pods can access this deployment
- ⚠️ RBAC (ServiceAccount, ClusterRole) not yet implemented - uses default service account
- Future: Network isolation and fine-grained permissions planned

### ⚠️ What IS Protected

| Threat | Protection | How |
|--------|-----------|-----|
| Host root access | ✓ Protected | Privileged mode isolated by pod boundary |
| Other pods' access | ⚠️ Partial | Default ClusterIP (need NetworkPolicy) |
| Portainer auth bypass | ⚠️ Depends | Must configure strong password |
| Resource exhaustion | ✓ Protected | CPU/memory limits enforced |
| Privilege escalation (Portainer) | ✓ Protected | allowPrivilegeEscalation: false, caps dropped |
| Unencrypted communication | ✗ Not protected | Socket is local, network is unencrypted |

### ⚠️ What IS NOT Protected

**If Portainer is compromised** (via weak password, XSS, etc):
- ✗ Full Docker daemon access via docker.sock
- ✗ Deploy arbitrary containers via DIND
- ✗ Inspect all container filesystems and layers
- ✗ Extract environment variables and secrets from containers
- ✗ Create and manage images and volumes
- ✗ Access all application data within managed containers

**If DIND container is compromised** (kernel vulnerability):
- ✗ Privileged container escape to host is possible
- ✗ Direct kernel access (DIND has full capabilities)
- ✗ Host filesystem access (depends on kernel, usually isolated)
- ✗ Potential node compromise via kernel bugs

**Network Attack Surface** (No NetworkPolicy):
- ✗ Unauthenticated access to Portainer (port 9000 accessible from any pod)
- ✗ No network segmentation (all pods can reach this service)
- ✗ No egress restrictions (pod can reach any external service)

### ⚠️ Deployment Scope

**What this deployment includes:**
- Single replica Pod with DIND (privileged) and Portainer (non-privileged) containers
- ClusterIP Service exposing Portainer on port 9000 and 8443 to cluster
- 50Gi PVC for Docker data, 1Gi PVC for Portainer data
- Health probes for container startup/readiness verification
- Resource limits to prevent exhaustion

**What is NOT included (future enhancements):**
- ❌ NetworkPolicy (all pods in cluster can access port 9000)
- ❌ RBAC/ServiceAccount (uses default service account)
- ❌ TLS termination (use Ingress for HTTPS)
- ❌ High availability (single replica, not suitable for HA)
- ❌ Backup automation (manual backup via kubectl)
- ❌ Security scanning/monitoring

### Security Decision Matrix

| Scenario | Safe? | Recommendation |
|----------|-------|-----------------|
| Personal dev machine, you alone | ✓ Yes | OK, no external access |
| Small team (2-5), internal network only | ✓ Yes | OK with NetworkPolicy + strong auth |
| Large company, multiple teams | ✗ No | Use Kubernetes RBAC instead |
| Production workloads | ✗ No | Use dedicated container registries + CD/CI |
| Multi-tenant cluster | ✗ No | NEVER, data isolation impossible |
| Accessible from internet | ✗ No | DANGEROUS, disable immediately |
| Running untrusted code | ✗ No | Compromised immediately |

## Future Enhancements (TODO)

### Sandbox Isolation Model (Planned)

This chart is designed to be a **minimal, secure foundation**. Future enhancements will add:

#### 1. **ServiceAccount and RBAC** (Planned)
```yaml
# TODO: Add ServiceAccount creation with minimal permissions
# Benefits:
# - Fine-grained control over K8s API access
# - Can set automountServiceAccountToken: false to prevent K8s API access
# - Defense-in-depth approach
# - Better pod isolation and identification
```

#### 2. **NetworkPolicy Support** (Planned)
```yaml
# TODO: Add NetworkPolicy for network isolation
# Benefits:
# - Restrict ingress: Only allow from trusted sources
# - Restrict egress: Only allow DNS, image downloads, DIND
# - Block Kubernetes API access (port 6443)
# - Zero-trust networking model
```

#### 3. **Sandbox Mode**
Once ServiceAccount and NetworkPolicy are added:
```yaml
# TODO: Document sandbox isolation mode
# - automountServiceAccountToken: false
# - NetworkPolicy blocks port 6443
# - Complete isolation from cluster resources
# - Suitable for untrusted/learning environments
```

### Current Limitations (No Isolation)

⚠️ **Current State** (Before enhancements):
```
✓ Portainer CAN manage Docker containers
✗ Portainer CAN access Kubernetes API (if credentials present)
✗ No network policy enforcement
✗ Default service account access allowed
```

These limitations will be addressed in future versions.

---

## Architecture

### Kubernetes Resources Created

| Resource | Name | Purpose |
|----------|------|---------|
| **Deployment** | `arx-sandbox` | Single pod with DIND + Portainer containers |
| **Service** | `arx-sandbox` | ClusterIP exposing ports 9000 (HTTP) and 8443 (HTTPS) |
| **PersistentVolumeClaim** | `arx-sandbox-docker` | 50Gi storage for Docker images and containers |
| **PersistentVolumeClaim** | `arx-sandbox-portainer` | 1Gi storage for Portainer database and config |

**NOT yet implemented:**
- ServiceAccount / RBAC (planned for fine-grained permissions)
- NetworkPolicy (planned for network isolation)
- Horizontal Pod Autoscaler (not recommended for DIND)

### Container Topology

```
Kubernetes Node
│
└─ Pod: arx-sandbox
   │
   ├─ InitContainer: wait-for-docker
   │  ├─ Image: docker:27-dind
   │  ├─ Mode: privileged (true)
   │  └─ Purpose: Prepare Docker socket directory
   │
   ├─ Container: dind (Docker daemon)
   │  ├─ Image: docker:28.5.1-dind
   │  ├─ Security: privileged: true (full Linux capabilities)
   │  ├─ Storage: /var/lib/docker (50Gi PVC)
   │  ├─ Socket: /var/run/docker.sock (emptyDir, shared with portainer)
   │  ├─ Health checks: liveness & readiness probes (exec docker ps)
   │  └─ Resources: 256Mi/250m request, 4Gi/2000m limit
   │
   └─ Container: portainer (Web Management UI)
      ├─ Image: portainer/portainer-ce:2.33.3-alpine
      ├─ Security: allowPrivilegeEscalation: false, capabilities drop ALL
      ├─ Ports: 9000 (HTTP), 8443 (HTTPS)
      ├─ Storage: /data (1Gi PVC)
      ├─ Docker: DOCKER_HOST=unix:///var/run/docker.sock
      └─ Resources: 256Mi/250m request, 512Mi/500m limit
```

### Volume Architecture

```
Persistent Volumes (Storage):
│
├─ PVC: arx-sandbox-docker (50Gi)
│  ├─ Mount: dind:/var/lib/docker
│  ├─ Data: Docker daemon data, images, running containers
│  ├─ Purpose: Long-term storage of images and container data
│  └─ ⚠️  SECURITY: Contains all application images and data
│
└─ PVC: arx-sandbox-portainer (1Gi)
   ├─ Mount: portainer:/data
   ├─ Data: Portainer config, database, auth tokens, settings
   ├─ Purpose: Portainer state persistence
   └─ ⚠️  SECURITY: Contains credentials and sensitive configuration

Ephemeral Volumes (Temporary):
│
└─ emptyDir: docker-socket
   ├─ Mount: dind:/var/run, portainer:/var/run (read-only)
   ├─ Data: Docker socket (/var/run/docker.sock)
   ├─ Lifetime: Pod lifetime (destroyed when pod deleted)
   └─ Purpose: IPC between containers
```

### Network Architecture

**Current State (No NetworkPolicy):**
```
Service: ClusterIP
├─ Ingress (Incoming):
│  ├─ Port 9000 (Portainer HTTP) - accessible from ANY pod in cluster
│  └─ Port 8443 (Portainer HTTPS) - accessible from ANY pod in cluster
│
└─ Egress (Outgoing):
   ├─ DIND: Docker socket only (internal, via emptyDir)
   ├─ Portainer: Can reach any external service (DNS, Docker Hub, etc.)
   └─ No network restrictions (not implemented)
```

**Future (with NetworkPolicy):**
- Restrict ingress to specific namespaces/pods
- Restrict egress to only necessary services (DNS, image downloads)
- Block Kubernetes API access from Portainer
- Deny-all default with explicit allow rules

### Security Boundaries

```
╔════════════════════════════════════════════╗
║        Host System (Protected)               ║
║  - Pod boundary isolates from host          ║
║  - Privileged mode still isolated by kernel ║
║  - No direct /root or /etc/shadow access    ║
╚════════════════════════════════════════════╝
           ↓ DIND Container (Privileged)
╔════════════════════════════════════════════╗
║   docker:28.5.1-dind (securityContext.     ║
║   privileged: true)                         ║
║  - Full Linux capabilities enabled          ║
║  - Direct Docker socket control             ║
║  - Storage: /var/lib/docker (10Gi PVC)     ║
╚════════════════════════════════════════════╝
           ↓ Portainer Container (Non-priv)
╔════════════════════════════════════════════╗
║   portainer/portainer-ce:2.33.3-alpine      ║
║   allowPrivilegeEscalation: false           ║
║   drop: ALL capabilities                    ║
║  - Access to DIND via docker.sock           ║
║  - Cannot escalate privileges               ║
║  - Cannot modify host system                ║
╚════════════════════════════════════════════╝
           ↓ Network Boundary (No NetworkPolicy)
╔════════════════════════════════════════════╗
║  Service: ClusterIP (ports 9000, 8443)     ║
║  - Accessible from ANY pod in cluster      ║
║  - No network restrictions enabled          ║
║  - egress: unrestricted (can reach internet)║
╚════════════════════════════════════════════╝
```

### Security Posture Summary

**✓ What IS Protected:**
- Pod boundary isolates from host filesystem and kernel
- Portainer securityContext prevents privilege escalation (allowPrivilegeEscalation: false)
- Resource limits prevent DoS attacks
- Service is ClusterIP (not exposed externally by default)

**✗ What IS NOT Protected:**
- No NetworkPolicy (any pod can access port 9000)
- No RBAC/ServiceAccount (uses default service account)
- Docker socket is accessible to Portainer (full container access)
- Portainer credentials only via basic HTTP auth
- Data not encrypted (PVCs are unencrypted)
- No TLS between components (docker.sock only)
- No audit logging configured
- Kernel vulnerabilities affect all pods on node

### Attack Scenarios & Mitigations

| Scenario | Impact | Mitigation |
|----------|--------|-----------|
| **Weak Portainer password** | Full Docker access, container escape | Use strong password (20+ chars), change default |
| **Portainer XSS/CSRF** | Full Docker access | Enable HTTPS with Ingress, keep Portainer updated |
| **Unauthorized pod access** | Can reach port 9000 | Implement NetworkPolicy (future) |
| **DIND kernel vulnerability** | Host compromise possible | Regular OS/kernel patching, OS security updates |
| **Unencrypted PVC storage** | Data accessible if disk stolen | Use encrypted storage class |
| **Docker socket misconfiguration** | Privilege escalation | Verify docker.sock permissions, avoid mounting elsewhere |

## Quick Start

### 1. Install Chart

```bash
helm install arx-sandbox ./charts/arx-sandbox \
  --namespace arx-sandbox \
  --create-namespace \
  --set portainer.adminPassword="YourSecurePassword123!@#"
```

### 2. Wait for Deployment

```bash
kubectl rollout status deployment/arx-sandbox -n arx-sandbox --timeout=5m
```

### 3. Access Portainer

```bash
kubectl port-forward svc/arx-sandbox 9000:9000 -n arx-sandbox
```

Then visit: `http://localhost:9000`
- Username: `admin`
- Password: `YourSecurePassword123!@#`

### 4. Verify Security Settings

```bash
# Check pod security context
kubectl get pod -n arx-sandbox -o jsonpath='{.items[0].spec.securityContext}'

# Check network policy
kubectl describe networkpolicy arx-sandbox -n arx-sandbox

# Check resource limits
kubectl describe deployment arx-sandbox -n arx-sandbox
```

## Configuration

### Required Configuration

```yaml
portainer:
  image:
    tag: "2.33.3-alpine"
  storage:
    size: "2Gi"  # Increase if storing large backups
  resources:
    limits:
      memory: "1Gi"
      cpu: "1000m"

dind:
  image:
    tag: "28.5.1-dind"
  resources:
    limits:
      memory: "8Gi"
      cpu: "4000m"
  storage:
    size: "100Gi"  # Increase for more container images
```

### Recommended Configuration for Security

```yaml
# Use encrypted storage class
portainer:
  storage:
    storageClass: "encrypted-fast-ssd"

dind:
  storage:
    storageClass: "encrypted-fast-ssd"

# Increase resources for production-like workloads
dind:
  resources:
    requests:
      memory: "2Gi"
      cpu: "1000m"
    limits:
      memory: "16Gi"
      cpu: "8000m"
```

## Security Best Practices

### Before Deployment

- [ ] Review [Threat Model](#security-considerations)
- [ ] Confirm this is a **trusted environment**
- [ ] Plan network isolation strategy
- [ ] Prepare strong admin password (20+ chars recommended)
- [ ] Plan backup/recovery procedures
- [ ] Review compliance requirements

### During Deployment

- [ ] Enable NetworkPolicy
- [ ] Configure ingress restrictions
- [ ] Set resource limits
- [ ] Enable audit logging
- [ ] Verify persistent volumes working
- [ ] Check pod security context applied

### After Deployment

- [ ] Change default admin password
- [ ] Test Portainer connectivity
- [ ] Verify NetworkPolicy enforced
- [ ] Enable monitoring/alerting
- [ ] Set up backup schedule
- [ ] Create runbook for incidents
- [ ] Document access procedures
- [ ] Schedule security audits

### Ongoing Operations

```bash
# Daily: Monitor pod health
kubectl logs -n arx-sandbox deployment/arx-sandbox -c portainer -f

# Weekly: Verify resource usage
kubectl top pod -n arx-sandbox
kubectl top node

# Monthly: Review audit logs
kubectl exec -n arx-sandbox deployment/arx-sandbox \
  -c portainer -- tail -100 /data/audit/audit.log

# Quarterly: Test disaster recovery
# 1. Backup PVC: kubectl get pvc -n arx-sandbox
# 2. Delete pod: kubectl delete pod -n arx-sandbox <pod-name>
# 3. Verify recovery from backup
```

## Troubleshooting

### Pod Stuck in CreatingContainer

```bash
# Check pod events
kubectl describe pod -n arx-sandbox -l app=arx-sandbox

# Check DIND startup logs
kubectl logs -n arx-sandbox deployment/arx-sandbox -c dind

# Wait for DIND to be ready (can take 1-2 minutes)
kubectl logs -n arx-sandbox deployment/arx-sandbox -c wait-for-docker
```

### Cannot Connect to Portainer

```bash
# Check service is running
kubectl get svc -n arx-sandbox

# Verify port forwarding
kubectl port-forward -n arx-sandbox svc/arx-sandbox 9000:9000

# Check firewall/network policy
kubectl get networkpolicies -n arx-sandbox
kubectl describe networkpolicy -n arx-sandbox arx-sandbox

# Verify pods are ready
kubectl get pods -n arx-sandbox
```

### DIND Permission Denied Errors

```bash
# Check DIND logs
kubectl logs -n arx-sandbox deployment/arx-sandbox -c dind

# Verify socket permissions
kubectl exec -n arx-sandbox deployment/arx-sandbox -c portainer \
  -- ls -la /var/run/docker.sock

# Check if DIND is ready
kubectl exec -n arx-sandbox deployment/arx-sandbox -c portainer \
  -- docker ps
```

### High Memory/CPU Usage

```bash
# Check actual resource usage
kubectl top pod -n arx-sandbox

# Reduce resource limits if safe
kubectl set resources deployment arx-sandbox \
  -n arx-sandbox --limits=cpu=500m,memory=512Mi

# Monitor Docker data growth
kubectl exec -n arx-sandbox deployment/arx-sandbox \
  -c dind -- du -sh /var/lib/docker
```

### NetworkPolicy Blocking Traffic

```bash
# Test connectivity
kubectl exec -n arx-sandbox deployment/arx-sandbox -c portainer \
  -- curl -v localhost:9000

# Check policy rules
kubectl describe networkpolicy -n arx-sandbox arx-sandbox

# Temporarily disable for debugging (not for production)
kubectl delete networkpolicy -n arx-sandbox arx-sandbox
```

## Advanced Configuration

### Customize Storage Sizes

Adjust storage allocation based on your needs:

```yaml
portainer:
  storage:
    size: "5Gi"  # Increase if storing large backups

dind:
  storage:
    size: "100Gi"  # Increase for more container images
```

### Customize Resource Limits

Adjust resources for your cluster capacity:

```yaml
portainer:
  resources:
    limits:
      memory: "1Gi"
      cpu: "1000m"

dind:
  resources:
    limits:
      memory: "8Gi"
      cpu: "4000m"
```

### Use Custom Storage Class

Specify a storage class if using fast/encrypted storage:

```yaml
portainer:
  storage:
    storageClass: "fast-ssd"

dind:
  storage:
    storageClass: "fast-ssd"
```

### Change Service Port

```yaml
portainer:
  service:
    port: 8080  # Access Portainer on port 8080 instead of 9000
```

## Backup & Recovery

### Backup Strategy

```bash
# Backup Portainer data
kubectl exec -n arx-sandbox deployment/arx-sandbox -c portainer \
  -- tar czf /data/backup-$(date +%Y%m%d).tar.gz /data

# Copy backup out of cluster
kubectl cp portainer/arx-sandbox-xxx:/data/backup-*.tar.gz ./backups/

# Verify backup
tar tzf backup-20241105.tar.gz | head
```

### Recovery Procedure

```bash
# 1. Delete existing pod
kubectl delete pod -n arx-sandbox <pod-name>

# 2. Pod will auto-restart with fresh DIND
kubectl wait --for=condition=ready pod -n arx-sandbox -l app=arx-sandbox

# 3. Restore backup
kubectl cp backup-20241105.tar.gz portainer/arx-sandbox-xxx:/tmp/
kubectl exec -n arx-sandbox deployment/arx-sandbox -c portainer \
  -- tar xzf /tmp/backup-20241105.tar.gz -C /

# 4. Restart pod to apply
kubectl delete pod -n arx-sandbox <pod-name>

# 5. Verify
kubectl logs -n arx-sandbox deployment/arx-sandbox -c portainer
```

## Monitoring & Alerting

### Prometheus Metrics

Add to your Prometheus scrape config:
```yaml
- job_name: 'arx-sandbox'
  kubernetes_sd_configs:
  - role: pod
    namespaces:
      names: [portainer]
  relabel_configs:
  - source_labels: [__meta_kubernetes_pod_label_app_kubernetes_io_name]
    action: keep
    regex: arx-sandbox
```

### Health Checks

```bash
# Portainer API health
curl http://localhost:9000/api/system/status

# Docker daemon health
kubectl exec -n arx-sandbox deployment/arx-sandbox -c portainer \
  -- docker ps

# PVC status
kubectl get pvc -n arx-sandbox
```

### Recommended Alerts

```yaml
- alert: PortainerPodDown
  expr: kube_deployment_status_replicas_available{deployment="arx-sandbox"} == 0
  for: 5m

- alert: PortainerHighMemory
  expr: container_memory_usage_bytes{pod=~"arx-sandbox.*"} > 512e6
  for: 10m

- alert: PortainerDiskFull
  expr: kubelet_volume_stats_used_bytes / kubelet_volume_stats_capacity_bytes > 0.9
```

## Uninstall

```bash
# Delete Helm release
helm uninstall arx-sandbox -n arx-sandbox

# Delete namespace (and all data)
kubectl delete namespace arx-sandbox

# WARNING: This also deletes persistent volumes with all Portainer data
```

## FAQs

**Q: Is this safe for production?**
A: No. This is explicitly designed for trusted development environments. Use proper container registries and CI/CD for production.

**Q: Can multiple teams use this?**
A: No. DIND exposes full Docker access. Only single-user or small trusted teams.

**Q: What happens if someone gets Portainer password?**
A: They can deploy arbitrary containers, access all container data, and potentially compromise applications. Strong passwords and network isolation are critical.

**Q: Why not use native Kubernetes resources?**
A: If you need container management, use `kubectl` and Kubernetes native features. Portainer DIND is for learning or internal-only scenarios.

**Q: How do I upgrade Portainer?**
A: Update the `image.portainer.tag` in values.yaml and redeploy: `helm upgrade arx-sandbox`

**Q: Can I use this with Ingress?**
A: Yes, but configure TLS and strong authentication. Never expose Portainer directly to the internet.

## Additional Resources

- [Portainer Documentation](https://docs.portainer.io)
- [Docker-in-Docker Documentation](https://docs.docker.com/engine/install/binaries/)
- [Kubernetes Security Best Practices](https://kubernetes.io/docs/concepts/security/)
- [Container Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)

## License

This Helm chart is provided as-is. Ensure you understand the risks before deployment.
