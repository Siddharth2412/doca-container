#!/bin/bash

TARGET_NODE="nv-arm01"
IMAGE_DIR="exported-images"

echo "Transferring DOCA images to $TARGET_NODE..."

# Copy image files to target node
scp exported-images/*.tar $TARGET_NODE:~/

# Load images on target node
ssh $TARGET_NODE << 'REMOTE_COMMANDS'
echo "Loading DOCA images..."
podman load -i doca-eth.tar
podman load -i doca-compress.tar
podman load -i doca-common.tar

# Verify images are loaded
echo "Verifying images..."
podman images | grep doca

# Clean up tar files
rm -f *.tar
REMOTE_COMMANDS

echo "Image transfer completed!"
