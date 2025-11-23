#!/bin/bash
# Script 5: Deploy Pega Platform 25.1

set -e

echo "========================================="
echo "Deploying Pega Platform 25.1"
echo "========================================="

NAMESPACE="pega"
RELEASE_NAME="pega-platform"
CONFIG_FILE="../config/pega-minimal.yaml"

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
echo "PRE-DEPLOYMENT CHECKLIST"
echo "========================================="
echo "Please verify the following before deploying:"
echo ""
echo "1. Database is running and accessible"
echo "   - PostgreSQL container: docker ps | grep pega-postgres"
echo "   - Connection test: docker exec pega-postgres pg_isready"
echo ""
echo "2. Pega Docker credentials are configured in:"
echo "   - config/pega-minimal.yaml"
echo "   - Or create docker-registry secret"
echo ""
echo "3. Database credentials are configured in:"
echo "   - config/pega-minimal.yaml"
echo "   - JDBC URL: jdbc:postgresql://host.minikube.internal:5432/pega"
echo ""
echo "4. Sufficient resources available:"
echo "   - CPU: 6+ cores"
echo "   - Memory: 16+ GB"
echo ""
read -p "Continue with deployment? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled"
    exit 0
fi

# Optional: Create Docker registry secret
echo ""
read -p "Do you want to create Docker registry secret? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Enter your Pega Docker registry credentials:"
    read -p "Username: " DOCKER_USERNAME
    read -sp "Password: " DOCKER_PASSWORD
    echo
    read -p "Email: " DOCKER_EMAIL
    
    kubectl create secret docker-registry pega-registry-secret \
        --docker-server=pega-docker.downloads.pega.com \
        --docker-username=$DOCKER_USERNAME \
        --docker-password=$DOCKER_PASSWORD \
        --docker-email=$DOCKER_EMAIL \
        --namespace=$NAMESPACE \
        --dry-run=client -o yaml | kubectl apply -f -
    
    echo "Docker registry secret created"
fi

# Optional: Create database secret
echo ""
read -p "Do you want to create database secret? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl apply -f ../config/database-secret.yaml -n $NAMESPACE
    echo "Database secret created"
fi

# Check if release already exists
if helm list -n $NAMESPACE | grep -q $RELEASE_NAME; then
    echo ""
    echo "Pega Platform release already exists"
    read -p "Do you want to upgrade it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Upgrading Pega Platform..."
        helm upgrade $RELEASE_NAME pega/pega \
            --namespace $NAMESPACE \
            --values $CONFIG_FILE \
            --wait \
            --timeout 90m
    else
        echo "Skipping deployment"
        exit 0
    fi
else
    echo ""
    echo "========================================="
    echo "Installing Pega Platform 25.1"
    echo "========================================="
    echo "  - Namespace: $NAMESPACE"
    echo "  - Release: $RELEASE_NAME"
    echo "  - Config: $CONFIG_FILE"
    echo "  - Action: install-deploy"
    echo ""
    echo "This will take approximately 30-60 minutes..."
    echo "You can monitor progress in another terminal:"
    echo "  kubectl get pods -n $NAMESPACE -w"
    echo ""
    
    helm install $RELEASE_NAME pega/pega \
        --namespace $NAMESPACE \
        --values $CONFIG_FILE \
        --wait \
        --timeout 90m
fi

echo ""
echo "Checking Pega deployment status..."
kubectl get pods -n $NAMESPACE
kubectl get svc -n $NAMESPACE

echo ""
echo "========================================="
echo "Pega Platform deployment initiated!"
echo "========================================="
echo ""
echo "Monitor deployment progress:"
echo "  kubectl get pods -n $NAMESPACE -w"
echo ""
echo "Check installer logs:"
echo "  kubectl logs -n $NAMESPACE -l job-name=pega-install -f"
echo ""
echo "Check web tier logs:"
echo "  kubectl logs -n $NAMESPACE -l app=pega,component=web -f"
echo ""
echo "Next step:"
echo "  Run ./06-verify-deployment.sh to verify and access Pega"
echo ""
