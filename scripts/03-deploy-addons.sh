#!/bin/bash
# Script 3: Deploy Pega Addons (Load Balancer, Metrics)

set -e

echo "========================================="
echo "Deploying Pega Addons"
echo "========================================="

NAMESPACE="pegaaddons"
RELEASE_NAME="pega-addons"
CONFIG_FILE="../config/addons-minimal.yaml"

# Check if kubectl is configured
if ! kubectl cluster-info &> /dev/null; then
    echo "ERROR: kubectl is not configured or cluster is not accessible"
    exit 1
fi

# Check if Helm is installed
if ! command -v helm &> /dev/null; then
    echo "ERROR: Helm is not installed"
    echo "Please install Helm 3: https://helm.sh/docs/intro/install/"
    exit 1
fi

# Add Pega Helm repository if not already added
echo "Adding Pega Helm repository..."
helm repo add pega https://pegasystems.github.io/pega-helm-charts 2>/dev/null || true
helm repo update

# Create namespace if it doesn't exist
if ! kubectl get namespace $NAMESPACE &> /dev/null; then
    echo "Creating namespace: $NAMESPACE"
    kubectl create namespace $NAMESPACE
else
    echo "Namespace $NAMESPACE already exists"
fi

# Check if release already exists
if helm list -n $NAMESPACE | grep -q $RELEASE_NAME; then
    echo "Addons release already exists"
    read -p "Do you want to upgrade it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Upgrading addons..."
        helm upgrade $RELEASE_NAME pega/addons \
            --namespace $NAMESPACE \
            --values $CONFIG_FILE \
            --wait \
            --timeout 10m
    else
        echo "Skipping deployment"
        exit 0
    fi
else
    echo ""
    echo "Installing Pega addons..."
    echo "  - Namespace: $NAMESPACE"
    echo "  - Release: $RELEASE_NAME"
    echo "  - Config: $CONFIG_FILE"
    echo ""
    
    helm install $RELEASE_NAME pega/addons \
        --namespace $NAMESPACE \
        --values $CONFIG_FILE \
        --wait \
        --timeout 10m
fi

echo ""
echo "Checking addon status..."
kubectl get pods -n $NAMESPACE

echo ""
echo "========================================="
echo "Pega Addons deployed successfully!"
echo "========================================="
echo ""
echo "Traefik (Load Balancer) is accessible on:"
echo "  - HTTP:  http://$(minikube ip):30080"
echo "  - HTTPS: https://$(minikube ip):30443"
echo ""
echo "Next steps:"
echo "  1. Run ./04-deploy-backingservices.sh (optional)"
echo "  2. Or skip to ./05-deploy-pega.sh"
echo ""
