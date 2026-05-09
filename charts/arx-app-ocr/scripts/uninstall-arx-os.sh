#!/usr/bin/env bash
# uninstall-arx-os.sh — Uninstall Arcor from ARX OS k3s (namespace arx-isv)
#
# Usage:
#   ./uninstall-arx-os.sh [--with-models] [--kubeconfig PATH]
#
# By default, model PVCs (arcor-qwen35-model, arcor-paddleocr-vl-model) are
# preserved via helm.sh/resource-policy: keep. Pass --with-models to delete them
# (requires ~35 GB re-download on next install).
set -euo pipefail

NAMESPACE="arx-isv"
RELEASE="arcor"
KUBECONFIG_PATH="${KUBECONFIG_PATH:-/app/tmp/0.kube-env/k3s-245.yaml}"
with_models=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --kubeconfig)  KUBECONFIG_PATH="$2"; shift 2 ;;
        --with-models) with_models=true;     shift   ;;
        *) printf 'Unknown argument: %s\n' "$1" >&2; exit 1 ;;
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

printf '=== Arcor ARX OS Uninstall ===\n'
printf 'Namespace:   %s\n' "${NAMESPACE}"
printf 'Release:     %s\n' "${RELEASE}"
if [[ "${with_models}" == "true" ]]; then
    printf 'Model PVCs:  WILL BE DELETED (next install re-downloads ~35 GB)\n'
else
    printf 'Model PVCs:  preserved (use --with-models to delete)\n'
fi
printf '\n'

# Helm uninstall
printf '=== Running helm uninstall ===\n'
if helm status "${RELEASE}" --namespace "${NAMESPACE}" &>/dev/null; then
    helm uninstall "${RELEASE}" --namespace "${NAMESPACE}"
    printf 'Helm release "%s" uninstalled.\n' "${RELEASE}"
else
    printf 'Release "%s" not found in namespace "%s" — skipping.\n' "${RELEASE}" "${NAMESPACE}"
fi

# Delete model PVCs if requested
if [[ "${with_models}" == "true" ]]; then
    printf '\n=== Deleting model PVCs ===\n'
    model_pvcs=("${RELEASE}-qwen35-model" "${RELEASE}-paddleocr-vl-model")
    for pvc in "${model_pvcs[@]}"; do
        if kubectl get pvc "${pvc}" -n "${NAMESPACE}" &>/dev/null; then
            kubectl delete pvc "${pvc}" -n "${NAMESPACE}"
            printf 'Deleted: %s\n' "${pvc}"
        else
            printf 'Not found (already deleted): %s\n' "${pvc}"
        fi
    done
fi

# Summary
printf '\n=== Uninstall complete ===\n'
printf 'Remaining PVCs in namespace %s:\n' "${NAMESPACE}"
kubectl get pvc -n "${NAMESPACE}" 2>/dev/null || printf '  (none)\n'
