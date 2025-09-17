#!/bin/bash
set -e

# Setup mise
mise trust
mise install
echo 'eval "$(mise activate bash)"' >> ~/.bashrc

# Setup Docker mirrors
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json > /dev/null << EOF
{
  "registry-mirrors": [
    "$MIRROR_CONTAINER_REGISTRY"
  ]
}
EOF
sudo killall -SIGHUP dockerd

# Docker login
echo $GITHUB_TOKEN | docker login ghcr.io -u $GITHUB_USERNAME --password-stdin
