#!/usr/bin/env bash
# install-arx-os.sh — Install Arcor via Helm on ARX OS k3s (namespace arx-isv)
#
# Usage:
#   ./install-arx-os.sh [--kubeconfig PATH] [--dry-run] [--no-nodeport]
#
# By default exposes Arcor on NodePort 31000 (http://192.168.5.245:31000).
# Pass --no-nodeport to use ClusterIP only (requires port-forward).
#
# Secrets (read from deployments/.env.sandbox or set as env vars):
#   ARCOR_ENCRYPTION_KEY, ARCOR_JWT_SECRETKEY, ARCOR_DATABASE_PASSWORD,
#   ARCOR_MCP_API_KEYS, ARCOR_LICENSE_KEYGEN_ACCOUNT_ID,
#   ARCOR_LICENSE_KEYGEN_PRODUCT_ID, ARCOR_LICENSE_KEYGEN_PUBLIC_KEY
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../../.." && pwd)"

NAMESPACE="arx-isv"
RELEASE="arcor"
# Kubeconfig is stored in the shared tmp directory (not inside the worktree).
# Override with --kubeconfig if running outside the devcontainer.
KUBECONFIG_PATH="${KUBECONFIG_PATH:-/app/tmp/0.kube-env/k3s-245.yaml}"

# Parse arguments
dry_run=false
nodeport=true
while [[ $# -gt 0 ]]; do
    case "$1" in
        --kubeconfig)   KUBECONFIG_PATH="$2"; shift 2 ;;
        --dry-run)      dry_run=true;          shift   ;;
        --no-nodeport)  nodeport=false;        shift   ;;
        *) printf 'Unknown argument: %s\n' "$1" >&2; exit 1 ;;
    esac
done

# Load secrets from .env.sandbox if present
env_file="${REPO_ROOT}/deployments/.env.sandbox"
if [[ -f "${env_file}" ]]; then
    printf 'Loading secrets from %s\n' "${env_file}"
    # shellcheck source=/dev/null
    source "${env_file}"
fi

# Default to empty so set -u doesn't fail when .env.sandbox is absent
ARCOR_ENCRYPTION_KEY="${ARCOR_ENCRYPTION_KEY:-}"
ARCOR_JWT_SECRETKEY="${ARCOR_JWT_SECRETKEY:-}"
ARCOR_DATABASE_PASSWORD="${ARCOR_DATABASE_PASSWORD:-}"
ARCOR_MCP_API_KEYS="${ARCOR_MCP_API_KEYS:-}"
ARCOR_LICENSE_KEYGEN_ACCOUNT_ID="${ARCOR_LICENSE_KEYGEN_ACCOUNT_ID:-}"
ARCOR_LICENSE_KEYGEN_PRODUCT_ID="${ARCOR_LICENSE_KEYGEN_PRODUCT_ID:-}"
ARCOR_LICENSE_KEYGEN_PUBLIC_KEY="${ARCOR_LICENSE_KEYGEN_PUBLIC_KEY:-}"

# Validate required secrets
missing=()
[[ -z "${ARCOR_ENCRYPTION_KEY}" ]]            && missing+=("ARCOR_ENCRYPTION_KEY")
[[ -z "${ARCOR_JWT_SECRETKEY}" ]]             && missing+=("ARCOR_JWT_SECRETKEY")
[[ -z "${ARCOR_DATABASE_PASSWORD}" ]]         && missing+=("ARCOR_DATABASE_PASSWORD")
[[ -z "${ARCOR_MCP_API_KEYS}" ]]              && missing+=("ARCOR_MCP_API_KEYS")
[[ -z "${ARCOR_LICENSE_KEYGEN_ACCOUNT_ID}" ]] && missing+=("ARCOR_LICENSE_KEYGEN_ACCOUNT_ID")
[[ -z "${ARCOR_LICENSE_KEYGEN_PRODUCT_ID}" ]] && missing+=("ARCOR_LICENSE_KEYGEN_PRODUCT_ID")
[[ -z "${ARCOR_LICENSE_KEYGEN_PUBLIC_KEY}" ]] && missing+=("ARCOR_LICENSE_KEYGEN_PUBLIC_KEY")

if [[ "${#missing[@]}" -gt 0 ]]; then
    printf 'Error: missing required secrets:\n' >&2
    printf '  %s\n' "${missing[@]}" >&2
    printf 'Set them as env vars or place .env.sandbox at %s\n' "${env_file}" >&2
    exit 1
fi

# Prerequisite check
for cmd in kubectl helm; do
    if ! command -v "${cmd}" &>/dev/null; then
        printf 'Error: %s not found in PATH\n' "${cmd}" >&2
        exit 1
    fi
done

if [[ ! -f "${KUBECONFIG_PATH}" ]]; then
    printf 'Error: kubeconfig not found: %s\n' "${KUBECONFIG_PATH}" >&2
    printf 'Tip: run /fetching-k3s-kubeconfig skill to fetch it\n' >&2
    exit 1
fi

export KUBECONFIG="${KUBECONFIG_PATH}"

printf '=== Arcor ARX OS Helm Install ===\n'
printf 'Cluster:   %s\n' "$(kubectl config current-context)"
printf 'Namespace: %s\n' "${NAMESPACE}"
printf 'Release:   %s\n' "${RELEASE}"
printf 'Chart:     %s\n' "${CHART_DIR}"
printf '\n'

# Create namespace if needed
if kubectl get namespace "${NAMESPACE}" &>/dev/null; then
    printf 'Namespace %s already exists.\n' "${NAMESPACE}"
else
    printf 'Creating namespace %s...\n' "${NAMESPACE}"
    kubectl create namespace "${NAMESPACE}"
fi

# Model cache check (informational only)
printf '\n=== model-registry PVC status ===\n'
if kubectl get pvc model-registry -n "${NAMESPACE}" &>/dev/null; then
    printf 'model-registry PVC exists — GGUF models cached, no re-download needed.\n'
else
    printf 'model-registry PVC not found — models will download on first run (~35 GB total).\n'
    printf 'First startup may take 10-30 min depending on network speed.\n'
fi

# Build helm command as array for shellcheck-safe expansion
helm_cmd=(
    helm upgrade --install "${RELEASE}" "${CHART_DIR}"
    --namespace "${NAMESPACE}"
    --force-conflicts
    --set "secret.encryptionKey=${ARCOR_ENCRYPTION_KEY}"
    --set "secret.jwtSecretKey=${ARCOR_JWT_SECRETKEY}"
    --set "secret.mcpApiKeys=${ARCOR_MCP_API_KEYS}"
    --set "postgres.auth.password=${ARCOR_DATABASE_PASSWORD}"
    --set "secret.license.keygenAccountId=${ARCOR_LICENSE_KEYGEN_ACCOUNT_ID}"
    --set "secret.license.keygenProductId=${ARCOR_LICENSE_KEYGEN_PRODUCT_ID}"
    --set "secret.license.keygenPublicKey=${ARCOR_LICENSE_KEYGEN_PUBLIC_KEY}"
)
if [[ "${nodeport}" == "true" ]]; then
    helm_cmd+=(--set "service.type=NodePort" --set "service.nodePort=31000")
fi
[[ "${dry_run}" == "true" ]] && helm_cmd+=("--dry-run")

printf '\n=== Running helm upgrade --install ===\n'
"${helm_cmd[@]}"

if [[ "${dry_run}" == "true" ]]; then
    printf '\nDry run complete.\n'
    exit 0
fi

# Wait for arcor deployment to become Ready
printf '\n=== Waiting for arcor deployment (timeout 5m) ===\n'
kubectl rollout status "deployment/${RELEASE}-arcor" \
    --namespace "${NAMESPACE}" \
    --timeout=300s

printf '\n=== Install complete ===\n\n'
if [[ "${nodeport}" == "true" ]]; then
    printf 'Direct access: http://192.168.5.245:31000\n'
    printf 'Health check:  curl http://192.168.5.245:31000/api/v1/health\n'
else
    printf 'Port-forward:  kubectl port-forward svc/%s-arcor 8000:8000 -n %s\n' "${RELEASE}" "${NAMESPACE}"
    printf 'Health check:  curl http://localhost:8000/api/v1/health\n'
fi
printf 'Watch pods:    kubectl get pods -n %s -w\n' "${NAMESPACE}"
