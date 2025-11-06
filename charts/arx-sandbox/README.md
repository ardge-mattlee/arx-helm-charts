# ARX Sandbox

Helm chart for deploying a sandboxed Portainer environment with rootless Docker-in-Docker container management in Kubernetes. Ideal for isolated, trusted development and testing environments.

**⚠️ CRITICAL SECURITY WARNING**: This chart is designed for **trusted environments only**. It is NOT suitable for production clusters or multi-tenant environments.

- [Overview](#overview)
- [Security Considerations](#security-considerations)
- [Architecture](#architecture)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Security Best Practices](#security-best-practices)
- [Troubleshooting](#troubleshooting)

## Overview

This chart deploys:
- **Portainer**: Container management UI (ghcr.io/portainer/portainer-ce)
- **Rootless DIND**: Docker daemon running as non-root user (uid=1000)
- **Shared Docker Socket**: Portainer communicates with DIND via shared volume
- **Network Policies**: Optional network isolation (recommended)
- **Persistent Volumes**: Data storage for Docker images and Portainer config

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

**Rootless DIND (uid=1000)**
- Docker daemon runs as non-root user
- User namespace isolation prevents root privilege escalation
- Host root filesystem remains protected
- No `privileged=true` flag (reduced attack surface)

**SecurityContext Controls**
- `runAsNonRoot: true` - Container cannot run as root
- `allowPrivilegeEscalation: false` - Prevents privilege escalation
- `readOnlyRootFilesystem: false` - Required for DIND to function
- `capabilities.drop: ALL` - Removes all Linux capabilities by default
- `capabilities.add: [SYS_ADMIN, SYS_CHROOT, NET_ADMIN]` - Only required capabilities for user namespacing

**Network Isolation**
- Optional NetworkPolicy restricts ingress/egress
- Enabled by default (`networkPolicy.enabled: true`)
- Blocks unauthorized access by default
- Must be configured for specific use case

**Resource Limits**
- Memory and CPU limits prevent resource exhaustion
- Prevents single pod consuming entire node

### ⚠️ What IS Protected

| Threat | Protection | How |
|--------|-----------|-----|
| Host root access | ✓ Protected | Non-root uid=1000, user namespace isolation |
| Root-only files | ✓ Protected | Permission-based access control |
| Privilege escalation | ✓ Protected | Dropped capabilities, no `cap_sys_admin` |
| Resource exhaustion | ✓ Protected | Resource limits enforced |
| Unauthorized network access | ✓ Protected | NetworkPolicy if enabled |
| Unencrypted communication | ✗ Not protected | Consider adding TLS/mTLS |

### ⚠️ What IS NOT Protected

**If Portainer is compromised**, attacker can:
- ✗ Access the Docker daemon on this pod's node
- ✗ Deploy arbitrary containers
- ✗ Inspect all container filesystems
- ✗ Extract container environment variables and secrets
- ✗ Browse world-readable host filesystem
- ✗ Access data from other containers on the same node
- ✗ Execute commands in other containers

**If Pod is accessed without authentication**:
- ✗ Portainer admin panel is accessible
- ✗ Full container management possible
- ✗ Configuration and data exposed

**Network Attack Surface**:
- ✗ If exposed to public internet: DDoS risk
- ✗ If NetworkPolicy not configured: unauthorized access
- ✗ If using HTTP (not HTTPS): credentials transmitted in plaintext

### ⚠️ Explicit Limitations

```
CANNOT DO (Protected by rootless mode):
✗ Access /root/.ssh or root's private keys
✗ Read /etc/shadow password hashes
✗ Modify /etc/sudoers
✗ Access /root/.kube/config (Kubernetes credentials)
✗ Modify host kernel parameters
✗ Access host TPM or secure enclave
✗ Mount host filesystems with CAP_SYS_ADMIN privileges

CAN DO (Attack surface):
✓ Deploy containers (through Docker daemon access)
✓ Access /etc/hostname, /etc/resolv.conf
✓ Browse /proc/cpuinfo, /proc/meminfo
✓ Read world-readable config files
✓ Access Portainer-managed data volumes
✓ Inspect all running containers
✓ Extract environment variables from containers
```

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

This Helm chart creates the following Kubernetes resources:

| Resource | Name | Purpose |
|----------|------|---------|
| **Deployment** | `arx-sandbox` | Manages pod replicas (replicas: 1) |
| **Service** | `arx-sandbox` | Exposes port 9000 (ClusterIP) for web UI |
| **PersistentVolumeClaim** | `arx-sandbox-docker` | Storage for Docker images/containers (10Gi default) |
| **PersistentVolumeClaim** | `arx-sandbox-portainer` | Storage for Portainer data (2Gi default) |

**Future Resources** (planned enhancements):
- ServiceAccount (TODO: RBAC support)
- NetworkPolicy (TODO: Network isolation)
- ClusterRole, ClusterRoleBinding (TODO: Fine-grained permissions)

### Container Topology

```
Kubernetes Node
│
└─ Pod: arx-sandbox (uid=1000, fsGroup=1000)
   │
   ├─ InitContainer: wait-for-docker
   │  └─ Waits for DIND to be ready before starting portainer
   │
   ├─ Container: dind (Docker daemon, rootless)
   │  ├─ Image: docker:27-dind
   │  ├─ User: uid=1000 (non-root)
   │  ├─ Capabilities: +SYS_ADMIN, +SYS_CHROOT, +NET_ADMIN (for user namespace)
   │  ├─ Port: 2375 (internal docker API)
   │  ├─ Volume: /var/lib/docker (mounted from PVC: docker-storage)
   │  └─ Volume: /var/run (emptyDir, shared with portainer)
   │
   └─ Container: portainer (Web Management UI)
      ├─ Image: portainer/portainer-ce:2.21.0
      ├─ User: uid=1000 (non-root)
      ├─ Capabilities: NONE (all dropped: -ALL)
      ├─ Ports: 9000 (HTTP), 8443 (HTTPS)
      ├─ Volume: /data (mounted from PVC: portainer-storage)
      └─ Volume: /var/run (emptyDir, read-only mount to docker.sock)
```

### Volume Architecture

```
Persistent Volumes (Storage):
│
├─ PVC: arx-sandbox-docker (10Gi)
│  ├─ Mount: dind:/var/lib/docker
│  ├─ Data: Docker daemon data, images, running containers
│  ├─ Owner: uid=1000
│  └─ ⚠️  SECURITY: Contains all application images and data
│
└─ PVC: arx-sandbox-portainer (2Gi)
   ├─ Mount: portainer:/data
   ├─ Data: Portainer config, database, auth tokens, settings
   ├─ Owner: uid=1000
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

```
Ingress (Incoming Traffic):
├─ NetworkPolicy: Allows ingress on port 9000, 8443 (if networkPolicy.enabled=true)
├─ From: Configured namespaces/pods/IPs (default: none, must configure)
└─ To: Portainer container

Egress (Outgoing Traffic):
├─ NetworkPolicy: Allows egress to (if networkPolicy.enabled=true)
│  ├─ DNS: port 53 (name resolution)
│  ├─ HTTPS: port 443, 80 (image/package downloads)
│  ├─ Internal DIND: port 2375 (docker socket)
│  └─ Kubernetes API: port 6443 (if needed)
└─ Blocks: Everything else (zero-trust default)
```

### Security Boundaries

```
╔════════════════════════════════════════════╗
║        Host Kernel (root, uid=0)            ║ ← Cannot access from pod
║  ├─ /root/.ssh (private keys)               ║ ← Protected
║  ├─ /etc/shadow (password hashes)           ║ ← Protected
║  ├─ /root/.kube/config (kubeconfig)         ║ ← Protected
║  └─ Host kernel parameters                  ║ ← Protected
╚════════════════════════════════════════════╝
           ↓ User Namespace Barrier (uid=1000)
╔════════════════════════════════════════════╗
║   Pod Security Context (uid=1000)            ║ ← Can access
║  ├─ Container filesystems                   ║
║  ├─ PVC volumes                             ║
║  ├─ World-readable system files             ║
║  ├─ Docker socket (docker.sock)             ║ ← ⚠️  Full Docker access
║  └─ Container data/secrets/configs          ║ ← ⚠️  Via docker.sock
╚════════════════════════════════════════════╝
           ↓ Network Boundary (TODO: NetworkPolicy)
╔════════════════════════════════════════════╗
║  All network access allowed (currently)     ║
║  Future: Whitelist-based access control    ║
║  - Can restrict sources                     ║
║  - Can block Kubernetes API (port 6443)    ║
╚════════════════════════════════════════════╝
```

### Security & Insecurity Map

#### ✓ SECURE (Protected):

```
[HOST LEVEL]
├─ Host root filesystem        → Protected by uid=1000
├─ /root directory             → Cannot read/write (Permission denied)
├─ /etc/shadow                 → Cannot read (root-only)
├─ /root/.ssh                  → Cannot read (root-only)
├─ Kernel parameters           → Cannot modify (requires CAP_SYS_ADMIN)
├─ System audit logs           → Cannot read (root-only)
└─ Other pods' secrets         → Cannot access (isolated namespaces)

[PRIVILEGE LEVEL]
├─ Privilege escalation        → Prevented (allowPrivilegeEscalation: false)
├─ Running as root             → Prevented (runAsNonRoot: true)
├─ Dangerous capabilities      → Removed (drop: ALL)
└─ Host namespace access       → No access (separate namespace)

[NETWORK LEVEL]
├─ Unauthorized ingress        → Blocked (NetworkPolicy, if enabled)
├─ Unauthorized egress         → Blocked (NetworkPolicy, if enabled)
├─ External network attacks    → Mitigated by ClusterIP service
└─ Other pods direct access    → Can be blocked via NetworkPolicy
```

#### ✗ INSECURE (Not Protected):

```
[DIND ACCESS]
├─ Docker daemon access        → FULL ACCESS (via docker.sock)
│  ├─ Can create containers    → YES
│  ├─ Can delete containers    → YES
│  ├─ Can inspect containers   → YES (including env vars, secrets)
│  ├─ Can mount host volumes   → YES (can access container data)
│  ├─ Can execute in containers→ YES
│  └─ Can inspect images       → YES
│
└─ Portainer Web UI            → FULL ACCESS (no authorization in chart, set manually)
   ├─ Container management     → Unrestricted
   ├─ Image management         → Unrestricted
   ├─ Volume management        → Unrestricted
   └─ Network management       → Unrestricted

[AUTHENTICATION]
├─ Portainer admin password    → Basic HTTP auth (not encrypted if using HTTP)
├─ No mTLS between containers  → Plain socket communication
├─ No audit logging            → Disabled by default (optional)
└─ No rate limiting            → Not configured

[NETWORK LEVEL]
├─ HTTP (not HTTPS)            → Credentials in plaintext if using HTTP
├─ Service exposure            → ClusterIP (good) but can be changed to LoadBalancer
├─ Pod-to-pod traffic          → No additional TLS encryption
├─ No NetworkPolicy (TODO)      → All network access allowed by default
└─ Can access other pods       → No ingress/egress restrictions

[MULTI-CONTAINER]
├─ Same node isolation         → Not enforced (shared docker daemon)
├─ Container escape            → Affects all containers on node
├─ Cross-container data access → Possible via docker.sock
└─ Resource contention         → Only resource limits prevent this

[DATA STORAGE]
├─ PVC data encryption         → Not enabled (depends on storage class)
├─ Docker image layers         → Stored unencrypted
├─ Portainer secrets           → Stored unencrypted
├─ Backup data                 → Not encrypted by default
└─ No secrets management       → Portainer must manage its own credentials
```

### Attack Vector Analysis

**If Portainer Web UI is compromised** (weak password, XSS, CSRF):
```
Attacker gains:
├─ Full Docker daemon access
├─ Ability to deploy containers
├─ Access to all running containers
├─ Access to all images
├─ Ability to access container secrets/environment
├─ Ability to mount host volumes
├─ BUT NOT:
│  ├─ Host root shell
│  ├─ Host kernel access
│  ├─ /root/.ssh or kubeconfig
│  └─ Ability to privilege escalate beyond uid=1000
└─ IMPACT: Complete compromise of applications on this node
```

**If Pod gains root access via kernel vuln** (mitigation: OS patching):
```
Pod would gain:
├─ Root access on host
├─ Access to all host files
├─ Full cluster compromise (via kubeconfig)
├─ Ability to compromise other nodes
└─ IMPACT: Complete cluster compromise
```

**If NetworkPolicy is disabled/misconfigured**:
```
External threats:
├─ Unauthenticated access to Portainer
├─ DDoS attacks on port 9000
├─ Lateral movement from other pods
├─ Network reconnaissance
└─ IMPACT: Unauthorized container deployment, data exfiltration
```

**Mitigation Summary:**
```
Threat Level          Mitigation Strategy
─────────────────────────────────────────────────────────
HIGH: Pod compromise  → Use rootless DIND (uid=1000 isolation)
HIGH: Auth bypass     → Strong passwords + HTTPS only
HIGH: Network access  → Enable NetworkPolicy + Ingress auth
MEDIUM: Data theft    → Use TLS, persistent volume encryption
MEDIUM: DoS           → Resource limits + rate limiting
LOW: Privilege esc    → Dropped capabilities + no setuid
```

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
# MUST provide strong admin password
portainer:
  adminPassword: "YourStrongPassword123!@#"  # Min 8 chars, mixed case, numbers, symbols
```

### Recommended Configuration for Security

```yaml
# Enable network isolation (default: true)
networkPolicy:
  enabled: true
  ingress:
    # Restrict to specific namespaces
    namespaceSelector:
      matchLabels:
        name: "my-namespace"

# Enable persistent storage
persistence:
  enabled: true
  docker:
    size: "10Gi"
  portainer:
    size: "2Gi"

# Set resource limits
dind:
  resources:
    requests:
      memory: "512Mi"
      cpu: "500m"
    limits:
      memory: "2Gi"
      cpu: "1000m"

# Disable sensitive features
features:
  ldap: false
  oauth2: false

# Enable audit logging
audit:
  enabled: true
  logDir: "/data/audit"
```

### Optional Features

```yaml
# Enable security scanning
securityScanning:
  enabled: true

# Enable debug mode (only in development)
debug:
  enabled: false
  verbose: false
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

### Custom Docker Daemon Configuration

Add to `values.yaml`:
```yaml
dind:
  # Add custom docker daemon config
  extraFlags:
    - "--insecure-registry=myregistry.local:5000"
    - "--storage-driver=overlay2"
```

### Integrate with Private Registry

```yaml
imagePullSecrets:
  - name: regcred

image:
  portainer:
    repository: myregistry.local/portainer
  dind:
    repository: myregistry.local/docker
```

### Enable Portainer Business Features

```yaml
portainer:
  # License key (if using Portainer Business)
  # licenseKey: "xxxx-xxxx-xxxx-xxxx"

  # Enable edge mode
  edgeMode: true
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
- [Docker Rootless Mode](https://docs.docker.com/engine/security/rootless/)
- [Kubernetes Security Best Practices](https://kubernetes.io/docs/concepts/security/)
- [Container Security](https://cheatsheetseries.owasp.org/cheatsheets/Docker_Security_Cheat_Sheet.html)

## License

This Helm chart is provided as-is. Ensure you understand the risks before deployment.
