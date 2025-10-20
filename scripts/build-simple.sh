#!/bin/bash

set -e
cd ~/doca-containers

echo "Building Simple DOCA Containers"
echo "==============================="

# Build simple containers
echo "Building DOCA ETH container..."
podman build -t doca-eth:latest -f dockerfiles/Dockerfile.doca-eth-simple .

echo "Building DOCA Compression container..."
podman build -t doca-compress:latest -f dockerfiles/Dockerfile.doca-compress-simple .

echo "Building DOCA Common container..."
podman build -t doca-common:latest -f dockerfiles/Dockerfile.doca-common-simple .

echo "All containers built successfully!"
podman images | grep doca
