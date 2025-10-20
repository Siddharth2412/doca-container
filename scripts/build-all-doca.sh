#!/bin/bash

set -e
cd ~/doca-containers

echo "Building DOCA Containers from Fresh Builds"
echo "==========================================="

# Verify podman
if ! command -v podman &> /dev/null; then
    echo "Installing podman..."
    sudo apt update && sudo apt install -y podman
fi

# Verify binaries exist
if [ ! -d "binaries" ] || [ -z "$(ls -A binaries)" ]; then
    echo "Error: No binaries found in binaries/ directory"
    echo "Run the build steps first to create the binaries"
    exit 1
fi

echo "Found binaries:"
ls -la binaries/

echo "Building containers..."

echo "1. Building DOCA ETH container..."
podman build -t doca-eth:latest -f dockerfiles/Dockerfile.doca-eth .

echo "2. Building DOCA Compression container..."
podman build -t doca-compress:latest -f dockerfiles/Dockerfile.doca-compress .

echo "3. Building DOCA Common container..."
podman build -t doca-common:latest -f dockerfiles/Dockerfile.doca-common .

echo "4. Building DOCA RDMA container..."
podman build -t doca-rdma:latest -f dockerfiles/Dockerfile.doca-rdma .

echo "All containers built successfully!"
echo ""
echo "Available images:"
podman images | grep doca
