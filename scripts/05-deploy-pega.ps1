# Script 5: Deploy Pega Platform 25.1
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Deploying Pega Platform 25.1" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

$NAMESPACE = "pega"
$RELEASE_NAME = "pega-platform"
$CONFIG_FILE = "..\config\pega-values.yaml" #"..\config\pega-minimal.yaml"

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
Write-Host "PRE-DEPLOYMENT CHECKLIST" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Please verify the following before deploying:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Database is running and accessible" -ForegroundColor White
Write-Host "   - PostgreSQL container: docker ps | findstr pega-postgres" -ForegroundColor Gray
Write-Host "   - Connection test: docker exec pega-postgres pg_isready" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Pega Docker credentials are configured in:" -ForegroundColor White
Write-Host "   - config\pega-minimal.yaml" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Database credentials are configured in:" -ForegroundColor White
Write-Host "   - config\pega-minimal.yaml" -ForegroundColor Gray
Write-Host "   - JDBC URL: jdbc:postgresql://host.docker.internal:5432/pega" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Sufficient resources allocated in Docker Desktop:" -ForegroundColor White
Write-Host "   - CPU: 6+ cores" -ForegroundColor Gray
Write-Host "   - Memory: 16+ GB" -ForegroundColor Gray
Write-Host ""

$response = Read-Host "Continue with deployment? (y/n)"
if ($response -ne 'y' -and $response -ne 'Y') {
    Write-Host "Deployment cancelled" -ForegroundColor Yellow
    exit 0
}

# Optional: Create Docker registry secret
Write-Host ""
$response = Read-Host "Do you want to create Docker registry secret? (y/n)"
if ($response -eq 'y' -or $response -eq 'Y') {
    Write-Host ""
    Write-Host "Enter your Pega Docker registry credentials:" -ForegroundColor Yellow
    $DOCKER_USERNAME = Read-Host "Username"
    $DOCKER_PASSWORD = Read-Host "Password" -AsSecureString
    $DOCKER_PASSWORD_PLAIN = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($DOCKER_PASSWORD))
    $DOCKER_EMAIL = Read-Host "Email"
    
    kubectl create secret docker-registry pega-registry-secret `
        --docker-server=pega-docker.downloads.pega.com `
        --docker-username=$DOCKER_USERNAME `
        --docker-password=$DOCKER_PASSWORD_PLAIN `
        --docker-email=$DOCKER_EMAIL `
        --namespace=$NAMESPACE `
        --dry-run=client -o yaml | kubectl apply -f -
    
    Write-Host "✓ Docker registry secret created" -ForegroundColor Green
}

# Check if release already exists
Write-Host ""
Write-Host "Checking for existing release..." -ForegroundColor Yellow
$releaseExists = helm list -n $NAMESPACE | Select-String $RELEASE_NAME

if ($releaseExists) {
    Write-Host ""
    Write-Host "Pega Platform release already exists" -ForegroundColor Yellow
    $response = Read-Host "Do you want to upgrade it? (y/n)"
    if ($response -eq 'y' -or $response -eq 'Y') {
        Write-Host ""
        Write-Host "Upgrading Pega Platform..." -ForegroundColor Yellow
        helm upgrade $RELEASE_NAME pega/pega `
            --namespace $NAMESPACE `
            --values $CONFIG_FILE `
            --debug `
            --wait `
            --timeout 90m
        
        if ($LASTEXITCODE -ne 0) {
            Write-Host "ERROR: Failed to upgrade Pega Platform" -ForegroundColor Red
            exit 1
        }
        Write-Host "✓ Pega Platform upgraded successfully" -ForegroundColor Green
    } else {
        Write-Host "Skipping deployment" -ForegroundColor Yellow
        exit 0
    }
} else {
    Write-Host ""
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "Installing Pega Platform 25.1" -ForegroundColor Cyan
    Write-Host "=========================================" -ForegroundColor Cyan
    Write-Host "  - Namespace: $NAMESPACE" -ForegroundColor White
    Write-Host "  - Release: $RELEASE_NAME" -ForegroundColor White
    Write-Host "  - Config: $CONFIG_FILE" -ForegroundColor White
    Write-Host "  - Action: install-deploy" -ForegroundColor White
    Write-Host ""
    Write-Host "This will take approximately 30-60 minutes..." -ForegroundColor Yellow
    Write-Host "You can monitor progress in another terminal:" -ForegroundColor Yellow
    Write-Host "  kubectl get pods -n $NAMESPACE -w" -ForegroundColor Gray
    Write-Host ""
    
    helm install $RELEASE_NAME pega/pega `
        --namespace $NAMESPACE `
        --values $CONFIG_FILE `
        --debug `
        --wait `
        --timeout 90m
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to install Pega Platform" -ForegroundColor Red
        Write-Host ""
        Write-Host "Check logs with:" -ForegroundColor Yellow
        Write-Host "  kubectl logs -n $NAMESPACE -l job-name=pega-install -f" -ForegroundColor Gray
        exit 1
    }
    Write-Host "✓ Pega Platform installed successfully" -ForegroundColor Green
}

Write-Host ""
Write-Host "Checking Pega deployment status..." -ForegroundColor Yellow
kubectl get pods -n $NAMESPACE
Write-Host ""
kubectl get svc -n $NAMESPACE

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Pega Platform deployment complete!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Monitor deployment:" -ForegroundColor Cyan
Write-Host "  kubectl get pods -n $NAMESPACE -w" -ForegroundColor White
Write-Host ""
Write-Host "Check installer logs:" -ForegroundColor Cyan
Write-Host "  kubectl logs -n $NAMESPACE -l job-name=pega-install -f" -ForegroundColor White
Write-Host ""
Write-Host "Check web tier logs:" -ForegroundColor Cyan
Write-Host "  kubectl logs -n $NAMESPACE -l app=pega,component=web -f" -ForegroundColor White
Write-Host ""
Write-Host "Next step:" -ForegroundColor Cyan
Write-Host "  Run .\06-verify-deployment.ps1 to verify and access Pega" -ForegroundColor White
Write-Host ""
