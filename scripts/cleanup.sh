#!/bin/bash
# Cleanup Script: Remove all Pega deployments and resources

set -e

echo "========================================="
echo "Pega Platform Cleanup"
echo "========================================="
echo ""
echo "This will remove:"
echo "  - Pega Platform deployment"
echo "  - Backing services"
echo "  - Addons"
echo "  - All namespaces and resources"
echo "  - PostgreSQL container and data"
echo ""
echo "WARNING: This action cannot be undone!"
echo ""

read -p "Are you sure you want to continue? (yes/no) " -r
echo
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "Cleanup cancelled"
    exit 0
fi

# Remove Pega Platform
echo ""
echo "Removing Pega Platform..."
if helm list -n pega | grep -q pega-platform; then
    helm uninstall pega-platform -n pega || true
    echo "✓ Pega Platform uninstalled"
else
    echo "  Pega Platform not found"
fi

# Remove Backing Services
echo ""
echo "Removing Backing Services..."
if helm list -n pegabackingservices | grep -q pega-backing; then
    helm uninstall pega-backing -n pegabackingservices || true
    echo "✓ Backing Services uninstalled"
else
    echo "  Backing Services not found"
fi

# Remove Addons
echo ""
echo "Removing Addons..."
if helm list -n pegaaddons | grep -q pega-addons; then
    helm uninstall pega-addons -n pegaaddons || true
    echo "✓ Addons uninstalled"
else
    echo "  Addons not found"
fi

# Delete PVCs
echo ""
echo "Removing Persistent Volume Claims..."
kubectl delete pvc --all -n pega 2>/dev/null || echo "  No PVCs in pega namespace"
kubectl delete pvc --all -n pegabackingservices 2>/dev/null || echo "  No PVCs in pegabackingservices namespace"
kubectl delete pvc --all -n pegaaddons 2>/dev/null || echo "  No PVCs in pegaaddons namespace"

# Delete namespaces
echo ""
echo "Removing namespaces..."
kubectl delete namespace pega 2>/dev/null || echo "  Namespace pega not found"
kubectl delete namespace pegabackingservices 2>/dev/null || echo "  Namespace pegabackingservices not found"
kubectl delete namespace pegaaddons 2>/dev/null || echo "  Namespace pegaaddons not found"

# Remove PostgreSQL
echo ""
read -p "Remove PostgreSQL container and data? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Removing PostgreSQL..."
    docker stop pega-postgres 2>/dev/null || echo "  Container not running"
    docker rm pega-postgres 2>/dev/null || echo "  Container not found"
    docker volume rm pega-postgres-data 2>/dev/null || echo "  Volume not found"
    echo "✓ PostgreSQL removed"
fi

# Stop Minikube
echo ""
read -p "Stop Minikube cluster? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Stopping Minikube..."
    minikube stop
    echo "✓ Minikube stopped"
    
    echo ""
    read -p "Delete Minikube cluster? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Deleting Minikube cluster..."
        minikube delete
        echo "✓ Minikube cluster deleted"
    fi
fi

echo ""
echo "========================================="
echo "Cleanup Complete"
echo "========================================="
echo ""
echo "All Pega resources have been removed."
echo ""
echo "To redeploy:"
echo "  1. Run ./01-setup-minikube.sh"
echo "  2. Run ./02-setup-database.sh"
echo "  3. Run ./03-deploy-addons.sh"
echo "  4. Run ./04-deploy-backingservices.sh (optional)"
echo "  5. Run ./05-deploy-pega.sh"
echo ""
