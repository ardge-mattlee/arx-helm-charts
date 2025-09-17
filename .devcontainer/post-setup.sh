#!/bin/bash
set -e

mkdir -p ~/.config/mise
ln -sf $PWD/.mise.toml ~/.config/mise/config.toml

# Activate mise environment
eval "$(mise activate bash)"

# Setup kubectl config
mkdir -p ~/.kube
kind get kubeconfig --name kind > ~/.kube/config 2>/dev/null || true
