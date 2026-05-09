#!/usr/bin/env bash
# activate-license.sh — Activate Arcor license via arcor-cli
#
# Usage:
#   ./activate-license.sh <license-key>
#   ./activate-license.sh [--server URL] <license-key>
#
# Example:
#   ./activate-license.sh 542BB6-CE4A59-E6100E-43A426-A53C89-V3
set -euo pipefail

SERVER="${SERVER:-http://192.168.5.245:31000}"

# Parse arguments
LICENSE_KEY=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --server) SERVER="$2"; shift 2 ;;
        -*) printf 'Unknown flag: %s\n' "$1" >&2; exit 1 ;;
        *)  LICENSE_KEY="$1"; shift ;;
    esac
done

if [[ -z "${LICENSE_KEY}" ]]; then
    printf 'Usage: %s [--server URL] <license-key>\n' "$0" >&2
    printf 'Default server: %s\n' "${SERVER}" >&2
    exit 1
fi

# Prerequisite check
if ! command -v arcor &>/dev/null; then
    printf 'Error: arcor not found in PATH\n' >&2
    exit 1
fi

printf 'Server: %s\n' "${SERVER}"

# Activate license
printf 'Activating license...\n'
arcor --server "${SERVER}" license activate "${LICENSE_KEY}"

# Confirm status
printf '\nVerifying license status...\n'
arcor --server "${SERVER}" license status --json
