#!/bin/bash
# Script 6: Verify Pega Deployment and Get Access Information

set -e

echo "========================================="
echo "Verifying Pega Platform Deployment"
echo "========================================="

NAMESPACE="pega"

# Check if kubectl is configured
if ! kubectl cluster-info &> /dev/null; then
    echo "ERROR: kubectl is not configured or cluster is not accessible"
    exit 1
fi

# Check if namespace exists
if ! kubectl get namespace $NAMESPACE &> /dev/null; then
    echo "ERROR: Namespace $NAMESPACE does not exist"
    echo "Please run ./05-deploy-pega.sh first"
    exit 1
fi

echo ""
echo "Checking pod status..."
kubectl get pods -n $NAMESPACE

echo ""
echo "Checking services..."
kubectl get svc -n $NAMESPACE

echo ""
echo "Checking ingress..."
kubectl get ingress -n $NAMESPACE 2>/dev/null || echo "No ingress configured"

echo ""
echo "========================================="
echo "Installation Status"
echo "========================================="

# Check if install job completed
if kubectl get job -n $NAMESPACE pega-install &> /dev/null; then
    JOB_STATUS=$(kubectl get job -n $NAMESPACE pega-install -o jsonpath='{.status.conditions[?(@.type=="Complete")].status}')
    if [ "$JOB_STATUS" == "True" ]; then
        echo "✓ Installation job completed successfully"
    else
        echo "⨯ Installation job is still running or failed"
        echo "Check logs with: kubectl logs -n $NAMESPACE -l job-name=pega-install -f"
    fi
else
    echo "⨯ Installation job not found"
fi

# Check web tier pods
WEB_READY=$(kubectl get pods -n $NAMESPACE -l app=pega,component=web -o jsonpath='{.items[*].status.conditions[?(@.type=="Ready")].status}' | grep -c "True" || echo "0")
WEB_TOTAL=$(kubectl get pods -n $NAMESPACE -l app=pega,component=web --no-headers 2>/dev/null | wc -l)

if [ "$WEB_READY" -eq "$WEB_TOTAL" ] && [ "$WEB_TOTAL" -gt 0 ]; then
    echo "✓ Web tier pods are ready ($WEB_READY/$WEB_TOTAL)"
else
    echo "⨯ Web tier pods are not ready ($WEB_READY/$WEB_TOTAL)"
    echo "Check logs with: kubectl logs -n $NAMESPACE -l app=pega,component=web"
fi

echo ""
echo "========================================="
echo "Access Information"
echo "========================================="

# Get Minikube IP
MINIKUBE_IP=$(minikube ip 2>/dev/null || echo "localhost")

# Get NodePort
NODE_PORT=$(kubectl get svc -n $NAMESPACE -o jsonpath='{.items[?(@.spec.type=="NodePort")].spec.ports[0].nodePort}' 2>/dev/null || echo "30080")

# Get service name
SERVICE_NAME=$(kubectl get svc -n $NAMESPACE -l app=pega -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || echo "pega-web")

echo ""
echo "Pega Platform Access URLs:"
echo ""
echo "1. Via NodePort (recommended for local):"
echo "   http://${MINIKUBE_IP}:${NODE_PORT}/prweb"
echo ""
echo "2. Via Port Forward:"
echo "   kubectl port-forward -n $NAMESPACE svc/${SERVICE_NAME} 8080:80"
echo "   Then access: http://localhost:8080/prweb"
echo ""
echo "3. Via Traefik LoadBalancer (if configured):"
echo "   http://${MINIKUBE_IP}:30080/prweb"
echo ""

echo "Default Credentials:"
echo "  Username: administrator@pega.com"
echo "  Password: install (or as configured)"
echo ""

echo "========================================="
echo "Useful Commands"
echo "========================================="
echo ""
echo "Monitor pods:"
echo "  kubectl get pods -n $NAMESPACE -w"
echo ""
echo "View web tier logs:"
echo "  kubectl logs -n $NAMESPACE -l app=pega,component=web -f"
echo ""
echo "View installer logs:"
echo "  kubectl logs -n $NAMESPACE -l job-name=pega-install -f"
echo ""
echo "Access pod shell:"
echo "  kubectl exec -it -n $NAMESPACE <pod-name> -- /bin/bash"
echo ""
echo "Port forward to Pega service:"
echo "  kubectl port-forward -n $NAMESPACE svc/${SERVICE_NAME} 8080:80"
echo ""
echo "View all resources:"
echo "  kubectl get all -n $NAMESPACE"
echo ""
echo "Describe pod (for troubleshooting):"
echo "  kubectl describe pod -n $NAMESPACE <pod-name>"
echo ""

echo "========================================="
echo "Health Checks"
echo "========================================="
echo ""

# Try to check health endpoint if service is ready
if [ "$WEB_READY" -gt 0 ]; then
    echo "Testing Pega health endpoint..."
    echo "(This may take a moment if pods are still starting up)"
    echo ""
    
    # Try to access health endpoint via port-forward
    kubectl port-forward -n $NAMESPACE svc/${SERVICE_NAME} 8080:80 &
    PF_PID=$!
    sleep 5
    
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/prweb 2>/dev/null | grep -q "200\|302"; then
        echo "✓ Pega is responding to HTTP requests"
    else
        echo "⨯ Pega is not responding yet (this is normal during startup)"
    fi
    
    kill $PF_PID 2>/dev/null || true
fi

echo ""
echo "========================================="
echo "Verification Complete"
echo "========================================="
echo ""
echo "If pods are not ready, wait a few minutes and run this script again."
echo "Installation can take 30-60 minutes for a complete deployment."
echo ""
