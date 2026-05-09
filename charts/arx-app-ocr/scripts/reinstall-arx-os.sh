#!/usr/bin/env bash
# reinstall-arx-os.sh — Uninstall Arcor (preserving model PVCs) then re-install
#
# Usage:
#   ./reinstall-arx-os.sh [same flags as install-arx-os.sh]
#
# Model PVCs (arcor-qwen35-model, arcor-paddleocr-vl-model) are preserved across
# uninstall due to helm.sh/resource-policy: keep, so models are not re-downloaded.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NAMESPACE="arx-isv"
RELEASE="arcor"
KUBECONFIG_PATH="${KUBECONFIG_PATH:-/app/tmp/0.kube-env/k3s-245.yaml}"
dry_run=false

# Parse flags — extract what we need, pass everything through to install-arx-os.sh
install_args=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --kubeconfig)
            KUBECONFIG_PATH="$2"
            install_args+=(--kubeconfig "$2")
            shift 2
            ;;
        --dry-run)
            dry_run=true
            install_args+=(--dry-run)
            shift
            ;;
        *)
            install_args+=("$1")
            shift
            ;;
    esac
done

# Prerequisite checks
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

printf '=== Arcor ARX OS Reinstall ===\n'
printf 'Namespace:   %s\n' "${NAMESPACE}"
printf 'Release:     %s\n' "${RELEASE}"
printf 'Model PVCs:  preserved (not re-downloaded)\n'
[[ "${dry_run}" == "true" ]] && printf 'Mode:        dry-run\n'
printf '\n'

if [[ "${dry_run}" == "true" ]]; then
    printf '[dry-run] Would uninstall helm release "%s" in namespace "%s"\n' "${RELEASE}" "${NAMESPACE}"
    printf '[dry-run] Would wait for all pods to terminate\n'
    printf '[dry-run] Would re-run install-arx-os.sh --dry-run\n\n'
    exec "${SCRIPT_DIR}/install-arx-os.sh" "${install_args[@]}"
fi

# Uninstall
printf '=== Uninstalling Arcor ===\n'
if helm status "${RELEASE}" --namespace "${NAMESPACE}" &>/dev/null; then
    helm uninstall "${RELEASE}" --namespace "${NAMESPACE}"
    printf 'Helm release uninstalled.\n'
else
    printf 'Release "%s" not found — skipping uninstall.\n' "${RELEASE}"
fi

# Wait for pods to terminate
printf '\n=== Waiting for pods to terminate (timeout 2m) ===\n'
if kubectl get pods -n "${NAMESPACE}" \
        --selector="app.kubernetes.io/instance=${RELEASE}" \
        --no-headers 2>/dev/null | grep -q .; then
    kubectl wait pod \
        --for=delete \
        --selector="app.kubernetes.io/instance=${RELEASE}" \
        --namespace="${NAMESPACE}" \
        --timeout=120s
fi
printf 'All pods terminated.\n'

# Re-install
printf '\n=== Re-installing Arcor ===\n'
exec "${SCRIPT_DIR}/install-arx-os.sh" "${install_args[@]}"
