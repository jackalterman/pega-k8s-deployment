# Cleanup Script: Remove all Pega deployments and resources
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Pega Platform Cleanup" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This will remove:" -ForegroundColor Yellow
Write-Host "  - Pega Platform deployment" -ForegroundColor White
Write-Host "  - Backing services" -ForegroundColor White
Write-Host "  - Addons" -ForegroundColor White
Write-Host "  - All namespaces and resources" -ForegroundColor White
Write-Host "  - PostgreSQL container and data" -ForegroundColor White
Write-Host ""
Write-Host "WARNING: This action cannot be undone!" -ForegroundColor Red
Write-Host ""

$response = Read-Host "Are you sure you want to continue? (type YES to confirm)"
if ($response -ne "YES") {
    Write-Host "Cleanup cancelled" -ForegroundColor Yellow
    exit 0
}

# Remove Pega Platform
Write-Host ""
Write-Host "Removing Pega Platform..." -ForegroundColor Yellow
$pegaExists = helm list -n pega 2>&1 | Select-String "pega-platform"
if ($pegaExists) {
    helm uninstall pega-platform -n pega 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Pega Platform uninstalled" -ForegroundColor Green
    } else {
        Write-Host "⨯ Failed to uninstall Pega Platform (may not exist)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  Pega Platform not found" -ForegroundColor Gray
}

# Remove Backing Services
Write-Host ""
Write-Host "Removing Backing Services..." -ForegroundColor Yellow
$backingExists = helm list -n pegabackingservices 2>&1 | Select-String "pega-backing"
if ($backingExists) {
    helm uninstall pega-backing -n pegabackingservices 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Backing Services uninstalled" -ForegroundColor Green
    } else {
        Write-Host "⨯ Failed to uninstall Backing Services (may not exist)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  Backing Services not found" -ForegroundColor Gray
}

# Remove Addons
Write-Host ""
Write-Host "Removing Addons..." -ForegroundColor Yellow
$addonsExist = helm list -n pegaaddons 2>&1 | Select-String "pega-addons"
if ($addonsExist) {
    helm uninstall pega-addons -n pegaaddons 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Addons uninstalled" -ForegroundColor Green
    } else {
        Write-Host "⨯ Failed to uninstall Addons (may not exist)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  Addons not found" -ForegroundColor Gray
}

# Delete PVCs
Write-Host ""
Write-Host "Removing Persistent Volume Claims..." -ForegroundColor Yellow
kubectl delete pvc --all -n pega 2>$null
kubectl delete pvc --all -n pegabackingservices 2>$null
kubectl delete pvc --all -n pegaaddons 2>$null
Write-Host "✓ PVCs removed (if any existed)" -ForegroundColor Green

# Delete namespaces
Write-Host ""
Write-Host "Removing namespaces..." -ForegroundColor Yellow

$namespaces = @("pega", "pegabackingservices", "pegaaddons")
foreach ($ns in $namespaces) {
    $nsExists = kubectl get namespace $ns 2>&1
    if ($LASTEXITCODE -eq 0) {
        kubectl delete namespace $ns 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Namespace $ns deleted" -ForegroundColor Green
        } else {
            Write-Host "⨯ Failed to delete namespace $ns" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  Namespace $ns not found" -ForegroundColor Gray
    }
}

# Remove PostgreSQL
Write-Host ""
$response = Read-Host "Remove PostgreSQL container and data? (y/n)"
if ($response -eq 'y' -or $response -eq 'Y') {
    Write-Host "Removing PostgreSQL..." -ForegroundColor Yellow
    
    docker stop pega-postgres 2>$null
    docker rm pega-postgres 2>$null
    docker volume rm pega-postgres-data 2>$null
    
    $containerExists = docker ps -a --filter "name=pega-postgres" --format "{{.Names}}"
    if ($containerExists -eq "pega-postgres") {
        Write-Host "⨯ Failed to remove PostgreSQL container" -ForegroundColor Yellow
    } else {
        Write-Host "✓ PostgreSQL removed" -ForegroundColor Green
    }
}

# Optional: Reset Kubernetes
Write-Host ""
$response = Read-Host "Reset Kubernetes cluster in Docker Desktop? (y/n)"
if ($response -eq 'y' -or $response -eq 'Y') {
    Write-Host ""
    Write-Host "To reset Kubernetes:" -ForegroundColor Yellow
    Write-Host "1. Open Docker Desktop" -ForegroundColor White
    Write-Host "2. Go to Troubleshoot → Reset Kubernetes Cluster" -ForegroundColor White
    Write-Host "3. Confirm the reset" -ForegroundColor White
    Write-Host "4. Wait for Kubernetes to restart" -ForegroundColor White
    Write-Host ""
    Write-Host "Note: This will remove ALL Kubernetes resources, not just Pega" -ForegroundColor Red
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Cleanup Complete" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "All Pega resources have been removed." -ForegroundColor White
Write-Host ""
Write-Host "To redeploy:" -ForegroundColor Cyan
Write-Host "  1. Run .\01-setup-docker-desktop.ps1" -ForegroundColor White
Write-Host "  2. Run .\02-setup-database.ps1" -ForegroundColor White
Write-Host "  3. Update config\pega-minimal.yaml with credentials" -ForegroundColor White
Write-Host "  4. Run .\03-deploy-addons.ps1" -ForegroundColor White
Write-Host "  5. Run .\04-deploy-backingservices.ps1 (optional)" -ForegroundColor White
Write-Host "  6. Run .\05-deploy-pega.ps1" -ForegroundColor White
Write-Host ""
