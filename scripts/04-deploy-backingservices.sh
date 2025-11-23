#!/bin/bash
# Script 4: Deploy Pega Backing Services (Search and Reporting Service)

set -e

echo "========================================="
echo "Deploying Pega Backing Services (SRS)"
echo "========================================="

NAMESPACE="pegabackingservices"
RELEASE_NAME="pega-backing"
CONFIG_FILE="../config/backingservices-minimal.yaml"

# Check if kubectl is configured
if ! kubectl cluster-info &> /dev/null; then
    echo "ERROR: kubectl is not configured or cluster is not accessible"
    exit 1
fi

# Check if Helm is installed
if ! command -v helm &> /dev/null; then
    echo "ERROR: Helm is not installed"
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

echo ""
echo "========================================="
echo "IMPORTANT: Elasticsearch Version"
echo "========================================="
echo "If you're using Kubernetes 1.25 or later, ensure that"
echo "Elasticsearch version in backingservices-minimal.yaml"
echo "is set to 7.17.3 or later."
echo ""
read -p "Press Enter to continue..."

# Check if release already exists
if helm list -n $NAMESPACE | grep -q $RELEASE_NAME; then
    echo "Backing services release already exists"
    read -p "Do you want to upgrade it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Upgrading backing services..."
        helm upgrade $RELEASE_NAME pega/backingservices \
            --namespace $NAMESPACE \
            --values $CONFIG_FILE \
            --wait \
            --timeout 15m
    else
        echo "Skipping deployment"
        exit 0
    fi
else
    echo ""
    echo "Installing Pega backing services..."
    echo "  - Namespace: $NAMESPACE"
    echo "  - Release: $RELEASE_NAME"
    echo "  - Config: $CONFIG_FILE"
    echo ""
    
    helm install $RELEASE_NAME pega/backingservices \
        --namespace $NAMESPACE \
        --values $CONFIG_FILE \
        --wait \
        --timeout 15m
fi

echo ""
echo "Checking backing services status..."
kubectl get pods -n $NAMESPACE
kubectl get svc -n $NAMESPACE

echo ""
echo "Waiting for SRS to be ready..."
kubectl wait --for=condition=ready pod \
    -l app=pega-search \
    -n $NAMESPACE \
    --timeout=300s

echo ""
echo "========================================="
echo "Backing Services deployed successfully!"
echo "========================================="
echo ""
echo "Search and Reporting Service is available at:"
kubectl get svc -n $NAMESPACE -l app=pega-search -o jsonpath='{.items[0].spec.clusterIP}'
echo ""
echo ""
echo "Next step:"
echo "  Run ./05-deploy-pega.sh to deploy Pega Platform"
echo ""
