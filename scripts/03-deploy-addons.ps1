# Script 3: Deploy Pega Addons
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deploying Pega Addons" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

$NAMESPACE = "pegaaddons"
$RELEASE_NAME = "pega-addons"
$CONFIG_FILE = "..\config\addons-minimal.yaml"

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
        Write-Host "Install Helm: choco install kubernetes-helm" -ForegroundColor Yellow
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
Write-Host "✓ Pega Helm repository added and updated" -ForegroundColor Green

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

# Check if release already exists
Write-Host ""
Write-Host "Checking for existing release..." -ForegroundColor Yellow
$releaseExists = helm list -n $NAMESPACE | Select-String $RELEASE_NAME

if ($releaseExists) {
    Write-Host "Addons release already exists" -ForegroundColor Yellow
    $response = Read-Host "Do you want to upgrade it? (y/n)"
    if ($response -eq 'y' -or $response -eq 'Y') {
        Write-Host ""
        Write-Host "Upgrading addons..." -ForegroundColor Yellow
        helm upgrade $RELEASE_NAME pega/addons `
            --namespace $NAMESPACE `
            --values $CONFIG_FILE `
            --wait `
            --timeout 10m
        
        if ($LASTEXITCODE -ne 0) {
            Write-Host "ERROR: Failed to upgrade addons" -ForegroundColor Red
            exit 1
        }
        Write-Host "✓ Addons upgraded successfully" -ForegroundColor Green
    } else {
        Write-Host "Skipping deployment" -ForegroundColor Yellow
        exit 0
    }
} else {
    Write-Host ""
    Write-Host "Installing Pega addons..." -ForegroundColor Yellow
    Write-Host "  - Namespace: $NAMESPACE" -ForegroundColor White
    Write-Host "  - Release: $RELEASE_NAME" -ForegroundColor White
    Write-Host "  - Config: $CONFIG_FILE" -ForegroundColor White
    Write-Host ""
    
    helm install $RELEASE_NAME pega/addons `
        --namespace $NAMESPACE `
        --values $CONFIG_FILE `
        --wait `
        --timeout 10m
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to install addons" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Addons installed successfully" -ForegroundColor Green
}

Write-Host ""
Write-Host "Checking addon status..." -ForegroundColor Yellow
kubectl get pods -n $NAMESPACE

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Pega Addons deployed successfully!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Services are accessible via Docker Desktop Kubernetes" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. (Optional) Run .\04-deploy-backingservices.ps1" -ForegroundColor White
Write-Host "  2. Or skip to .\05-deploy-pega.ps1" -ForegroundColor White
Write-Host ""
