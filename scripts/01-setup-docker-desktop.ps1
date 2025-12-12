# Script 1: Setup Docker Desktop Kubernetes for Pega Deployment
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Setting up Docker Desktop Kubernetes for Pega 25.1" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
Write-Host "Checking Docker Desktop status..." -ForegroundColor Yellow
try {
    $dockerInfo = docker info 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Docker Desktop is not running" -ForegroundColor Red
        Write-Host "Please start Docker Desktop and ensure Kubernetes is enabled" -ForegroundColor Red
        Write-Host ""
        Write-Host "To enable Kubernetes:" -ForegroundColor Yellow
        Write-Host "1. Open Docker Desktop" -ForegroundColor Yellow
        Write-Host "2. Go to Settings → Kubernetes" -ForegroundColor Yellow
        Write-Host "3. Check 'Enable Kubernetes'" -ForegroundColor Yellow
        Write-Host "4. Click 'Apply and Restart'" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "✓ Docker Desktop is running" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Docker Desktop is not accessible" -ForegroundColor Red
    exit 1
}

# Check if Kubernetes is enabled
Write-Host ""
Write-Host "Checking Kubernetes status..." -ForegroundColor Yellow
try {
    $k8sInfo = kubectl cluster-info 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Kubernetes is not enabled in Docker Desktop" -ForegroundColor Red
        Write-Host ""
        Write-Host "To enable Kubernetes:" -ForegroundColor Yellow
        Write-Host "1. Open Docker Desktop" -ForegroundColor Yellow
        Write-Host "2. Go to Settings → Kubernetes" -ForegroundColor Yellow
        Write-Host "3. Check 'Enable Kubernetes'" -ForegroundColor Yellow
        Write-Host "4. Click 'Apply and Restart'" -ForegroundColor Yellow
        Write-Host "5. Wait for Kubernetes to start (green indicator)" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "✓ Kubernetes is enabled and running" -ForegroundColor Green
} catch {
    Write-Host "ERROR: kubectl is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Install kubectl: choco install kubernetes-cli" -ForegroundColor Yellow
    exit 1
}

# Check if Helm is installed
Write-Host ""
Write-Host "Checking Helm installation..." -ForegroundColor Yellow
try {
    $helmVersion = helm version --short 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Helm is not installed" -ForegroundColor Red
        Write-Host "Install Helm: choco install kubernetes-helm" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "✓ Helm is installed: $helmVersion" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Helm is not installed or not in PATH" -ForegroundColor Red
    exit 1
}

# Get cluster info
Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Kubernetes Cluster Information" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

kubectl cluster-info
kubectl get nodes

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Docker Desktop Resources" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Recommended Resources for Pega:" -ForegroundColor Yellow
Write-Host "  - CPUs: 6" -ForegroundColor Yellow
Write-Host "  - Memory: 16GB" -ForegroundColor Yellow
Write-Host "  - Disk: 60GB" -ForegroundColor Yellow
Write-Host ""
Write-Host "To adjust resources:" -ForegroundColor Yellow
Write-Host "1. Open Docker Desktop" -ForegroundColor Yellow
Write-Host "2. Go to Settings → Resources" -ForegroundColor Yellow
Write-Host "3. Adjust CPUs, Memory, and Disk" -ForegroundColor Yellow
Write-Host "4. Click 'Apply and Restart'" -ForegroundColor Yellow

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Run .\02-setup-database.ps1 to setup PostgreSQL" -ForegroundColor White
Write-Host "  2. Update config\pega-minimal.yaml with your Pega credentials" -ForegroundColor White
Write-Host ""
