# Script 4: Deploy Pega Backing Services (SRS)
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deploying Pega Backing Services (SRS)" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

$NAMESPACE = "pegabackingservices"
$RELEASE_NAME = "pega-backing"
$CONFIG_FILE = "..\config\backingservices-values.yaml" #"..\config\backingservices-minimal.yaml"

# Check if kubectl is configured
Write-Host "Checking Kubernetes connection..." -ForegroundColor Yellow
try {
    kubectl cluster-info | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: kubectl is not configured or cluster is not accessible" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Kubernetes cluster is accessible" -ForegroundColor Green
} catch {
    Write-Host "ERROR: kubectl is not available" -ForegroundColor Red
    exit 1
}

# Check if Helm is installed
Write-Host "Checking Helm installation..." -ForegroundColor Yellow
try {
    helm version --short | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Helm is not installed" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Helm is installed" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Helm is not available" -ForegroundColor Red
    exit 1
}

# Add Pega Helm repository
Write-Host ""
Write-Host "Adding Pega Helm repository..." -ForegroundColor Yellow
helm repo add pega https://pegasystems.github.io/pega-helm-charts 2>&1 | Out-Null
helm repo update | Out-Null
Write-Host "✓ Pega Helm repository updated" -ForegroundColor Green

# Create namespace if it doesn't exist
Write-Host ""
Write-Host "Checking namespace..." -ForegroundColor Yellow
$namespaceExists = kubectl get namespace $NAMESPACE 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Creating namespace: $NAMESPACE" -ForegroundColor Yellow
    kubectl create namespace $NAMESPACE
    Write-Host "✓ Namespace created" -ForegroundColor Green
} else {
    Write-Host "✓ Namespace $NAMESPACE already exists" -ForegroundColor Green
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "IMPORTANT: Elasticsearch Version" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Docker Desktop typically uses the latest Kubernetes version." -ForegroundColor Yellow
Write-Host "The config is set to use Elasticsearch 7.17.3 which is" -ForegroundColor Yellow
Write-Host "compatible with Kubernetes 1.25+." -ForegroundColor Yellow
Write-Host ""
$response = Read-Host "Press Enter to continue..."

# Check if release already exists
Write-Host ""
Write-Host "Checking for existing release..." -ForegroundColor Yellow
$releaseExists = helm list -n $NAMESPACE | Select-String $RELEASE_NAME

if ($releaseExists) {
    Write-Host "Backing services release already exists" -ForegroundColor Yellow
    $response = Read-Host "Do you want to upgrade it? (y/n)"
    if ($response -eq 'y' -or $response -eq 'Y') {
        Write-Host ""
        Write-Host "Upgrading backing services..." -ForegroundColor Yellow
        helm upgrade $RELEASE_NAME pega/backingservices `
            --namespace $NAMESPACE `
            --values $CONFIG_FILE `
            --debug `
            --wait `
            --timeout 15m
        
        if ($LASTEXITCODE -ne 0) {
            Write-Host "ERROR: Failed to upgrade backing services" -ForegroundColor Red
            exit 1
        }
        Write-Host "✓ Backing services upgraded successfully" -ForegroundColor Green
    } else {
        Write-Host "Skipping deployment" -ForegroundColor Yellow
        exit 0
    }
} else {
    Write-Host ""
    Write-Host "Installing Pega backing services..." -ForegroundColor Yellow
    Write-Host "  - Namespace: $NAMESPACE" -ForegroundColor White
    Write-Host "  - Release: $RELEASE_NAME" -ForegroundColor White
    Write-Host "  - Config: $CONFIG_FILE" -ForegroundColor White
    Write-Host ""
    Write-Host "This may take 5-10 minutes..." -ForegroundColor Yellow
    Write-Host ""
    
    helm install $RELEASE_NAME pega/backingservices `
        --namespace $NAMESPACE `
        --values $CONFIG_FILE `
        --wait `
        --timeout 15m
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to install backing services" -ForegroundColor Red
        Write-Host ""
        Write-Host "Check logs with:" -ForegroundColor Yellow
        Write-Host "  kubectl get pods -n $NAMESPACE" -ForegroundColor Gray
        Write-Host "  kubectl logs -n $NAMESPACE -l app=pega-search" -ForegroundColor Gray
        exit 1
    }
    Write-Host "✓ Backing services installed successfully" -ForegroundColor Green
}

Write-Host ""
Write-Host "Checking backing services status..." -ForegroundColor Yellow
kubectl get pods -n $NAMESPACE
Write-Host ""
kubectl get svc -n $NAMESPACE

Write-Host ""
Write-Host "Waiting for SRS to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod `
    -l app=pega-search `
    -n $NAMESPACE `
    --timeout=300s

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Search and Reporting Service is ready" -ForegroundColor Green
} else {
    Write-Host "⨯ Timeout waiting for SRS. Check pod status:" -ForegroundColor Yellow
    Write-Host "  kubectl get pods -n $NAMESPACE" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Backing Services deployed successfully!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Search and Reporting Service is available internally at:" -ForegroundColor Cyan
$serviceIP = kubectl get svc -n $NAMESPACE -l app=pega-search -o jsonpath='{.items[0].spec.clusterIP}' 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  http://${serviceIP}" -ForegroundColor White
}
Write-Host ""
Write-Host "Next step:" -ForegroundColor Cyan
Write-Host "  Run .\05-deploy-pega.ps1 to deploy Pega Platform" -ForegroundColor White
Write-Host ""
