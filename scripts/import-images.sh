#!/bin/bash

echo "Importing DOCA images into container runtime..."

# Import into podman (if needed on other nodes)
if command -v podman &> /dev/null; then
    echo "Importing to podman..."
    podman load -i exported-images/doca-eth.tar
    podman load -i exported-images/doca-compress.tar
    podman load -i exported-images/doca-common.tar
fi

# Import into Docker (if available and needed)
if command -v docker &> /dev/null; then
    echo "Importing to docker..."
    docker load -i exported-images/doca-eth.tar
    docker load -i exported-images/doca-compress.tar
    docker load -i exported-images/doca-common.tar
fi

echo "Images imported successfully"
