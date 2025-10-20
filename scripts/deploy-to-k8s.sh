#!/bin/bash

set -e

echo "Deploying DOCA Applications to Kubernetes"
echo "=========================================="

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "Error: kubectl not found. Please install kubectl first."
    exit 1
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo "Error: Cannot connect to Kubernetes cluster"
    echo "Please configure kubectl to connect to your cluster"
    exit 1
fi

cd ~/doca-containers

# Create namespace
echo "Creating DOCA namespace..."
kubectl apply -f k8s-manifests/namespace.yaml

# Apply ConfigMap
echo "Creating DOCA configuration..."
kubectl apply -f k8s-manifests/doca-config.yaml

# Deploy DOCA Common DaemonSet
echo "Deploying DOCA Common DaemonSet..."
kubectl apply -f k8s-manifests/doca-common-daemonset.yaml

# Deploy DOCA ETH application
echo "Deploying DOCA ETH application..."
kubectl apply -f k8s-manifests/doca-eth-deployment.yaml

# Wait for deployments to be ready
echo "Waiting for deployments to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/doca-eth-deployment -n doca-system

# Run compression job
echo "Running DOCA compression job..."
kubectl apply -f k8s-manifests/doca-compress-job.yaml

echo "Deployment completed successfully!"
echo ""
echo "Checking deployment status..."
kubectl get all -n doca-system
