#!/bin/bash
# Script 1: Setup Minikube for Pega Deployment

set -e

echo "========================================="
echo "Setting up Minikube for Pega 25.1"
echo "========================================="

# Configuration
MINIKUBE_CPUS=6
MINIKUBE_MEMORY=16384
MINIKUBE_DISK=50g
K8S_VERSION="v1.28.0"

# Check if minikube is installed
if ! command -v minikube &> /dev/null; then
    echo "ERROR: Minikube is not installed"
    echo "Please install minikube first: https://minikube.sigs.k8s.io/docs/start/"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl is not installed"
    echo "Please install kubectl first: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if minikube is already running
if minikube status &> /dev/null; then
    echo "Minikube is already running"
    read -p "Do you want to delete and recreate it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Stopping and deleting existing minikube cluster..."
        minikube stop
        minikube delete
    else
        echo "Using existing minikube cluster"
        exit 0
    fi
fi

echo "Starting Minikube with:"
echo "  - CPUs: $MINIKUBE_CPUS"
echo "  - Memory: ${MINIKUBE_MEMORY}MB"
echo "  - Disk: $MINIKUBE_DISK"
echo "  - Kubernetes: $K8S_VERSION"
echo ""

# Start minikube
minikube start \
    --cpus=$MINIKUBE_CPUS \
    --memory=$MINIKUBE_MEMORY \
    --disk-size=$MINIKUBE_DISK \
    --kubernetes-version=$K8S_VERSION \
    --driver=docker

echo ""
echo "Enabling required addons..."

# Enable addons
minikube addons enable ingress
minikube addons enable metrics-server
minikube addons enable storage-provisioner
minikube addons enable default-storageclass

echo ""
echo "Waiting for addons to be ready..."
sleep 10

# Verify cluster
echo ""
echo "Verifying cluster status..."
kubectl cluster-info
kubectl get nodes

echo ""
echo "========================================="
echo "Minikube setup complete!"
echo "========================================="
echo ""
echo "Minikube IP: $(minikube ip)"
echo "Kubernetes Version: $(kubectl version --short 2>/dev/null | grep Server || kubectl version --output=json | jq -r '.serverVersion.gitVersion')"
echo ""
echo "Next steps:"
echo "  1. Run ./02-setup-database.sh to setup PostgreSQL"
echo "  2. Update config files with your Pega credentials"
echo ""
