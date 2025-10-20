#!/bin/bash

echo "Complete DOCA Kubernetes Deployment Pipeline"
echo "============================================"

cd ~/doca-containers

# Step 1: Export images
echo "Step 1: Exporting container images..."
podman save doca-eth:latest -o exported-images/doca-eth.tar
podman save doca-compress:latest -o exported-images/doca-compress.tar  
podman save doca-common:latest -o exported-images/doca-common.tar

# Step 2: Load images to container runtime (if using different runtime)
# Uncomment if your k8s cluster uses docker instead of podman
# docker load -i exported-images/doca-eth.tar
# docker load -i exported-images/doca-compress.tar
# docker load -i exported-images/doca-common.tar

# Step 3: Deploy to Kubernetes
echo "Step 2: Deploying to Kubernetes..."
./scripts/deploy-to-k8s.sh

# Step 4: Wait and verify
echo "Step 3: Verifying deployment..."
sleep 30
./scripts/monitor-doca-k8s.sh status

echo ""
echo "Pipeline completed!"
echo ""
echo "Useful commands:"
echo "  ./scripts/monitor-doca-k8s.sh status      - Check status"
echo "  ./scripts/monitor-doca-k8s.sh exec-eth    - Access ETH container"
echo "  ./scripts/monitor-doca-k8s.sh test-eth    - Run ETH test"
echo "  ./scripts/monitor-doca-k8s.sh cleanup     - Remove everything"
