#!/bin/bash

echo "Loading DOCA images into Kubernetes container runtime..."

cd ~/doca-containers

# Detect container runtime
if command -v ctr >/dev/null 2>&1; then
    echo "Using containerd (ctr)..."
    sudo ctr -n k8s.io images import exported-images/doca-eth.tar
    sudo ctr -n k8s.io images import exported-images/doca-compress.tar
    sudo ctr -n k8s.io images import exported-images/doca-common.tar
    
    echo "Verifying images:"
    sudo ctr -n k8s.io images list | grep doca
    
elif command -v docker >/dev/null 2>&1; then
    echo "Using Docker..."
    docker load -i exported-images/doca-eth.tar
    docker load -i exported-images/doca-compress.tar
    docker load -i exported-images/doca-common.tar
    
    echo "Verifying images:"
    docker images | grep doca
    
else
    echo "Error: Neither ctr nor docker found"
    exit 1
fi

echo "Images loaded successfully into Kubernetes runtime"
