# Script 6: Verify Pega Deployment and Get Access Information
# PowerShell Script for Windows

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Verifying Pega Platform Deployment" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

$NAMESPACE = "pega"

# Check if kubectl is configured
try {
    kubectl cluster-info | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: kubectl is not configured or cluster is not accessible" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "ERROR: kubectl is not available" -ForegroundColor Red
    exit 1
}

# Check if namespace exists
$namespaceExists = kubectl get namespace $NAMESPACE 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Namespace $NAMESPACE does not exist" -ForegroundColor Red
    Write-Host "Please run .\05-deploy-pega.ps1 first" -ForegroundColor Yellow
    exit 1
}

Write-Host "Checking pod status..." -ForegroundColor Yellow
kubectl get pods -n $NAMESPACE

Write-Host ""
Write-Host "Checking services..." -ForegroundColor Yellow
kubectl get svc -n $NAMESPACE

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Installation Status" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Check if install job completed
$jobExists = kubectl get job -n $NAMESPACE pega-install 2>&1
if ($LASTEXITCODE -eq 0) {
    $jobStatus = kubectl get job -n $NAMESPACE pega-install -o jsonpath='{.status.conditions[?(@.type=="Complete")].status}' 2>&1
    if ($jobStatus -eq "True") {
        Write-Host "✓ Installation job completed successfully" -ForegroundColor Green
    } else {
        Write-Host "⨯ Installation job is still running or failed" -ForegroundColor Yellow
        Write-Host "Check logs with: kubectl logs -n $NAMESPACE -l job-name=pega-install -f" -ForegroundColor Gray
    }
} else {
    Write-Host "⨯ Installation job not found" -ForegroundColor Yellow
}

# Check web tier pods
$webPods = kubectl get pods -n $NAMESPACE -l app=pega,component=web -o json 2>&1 | ConvertFrom-Json
$webReady = 0
$webTotal = 0

if ($webPods.items) {
    $webTotal = $webPods.items.Count
    foreach ($pod in $webPods.items) {
        $conditions = $pod.status.conditions | Where-Object { $_.type -eq "Ready" }
        if ($conditions.status -eq "True") {
            $webReady++
        }
    }
}

if ($webReady -eq $webTotal -and $webTotal -gt 0) {
    Write-Host "✓ Web tier pods are ready ($webReady/$webTotal)" -ForegroundColor Green
} else {
    Write-Host "⨯ Web tier pods are not ready ($webReady/$webTotal)" -ForegroundColor Yellow
    Write-Host "Check logs with: kubectl logs -n $NAMESPACE -l app=pega,component=web" -ForegroundColor Gray
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Access Information" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Get service details
$services = kubectl get svc -n $NAMESPACE -l app=pega -o json 2>&1 | ConvertFrom-Json
$serviceName = "pega-web"

if ($services.items) {
    $pegaService = $services.items[0]
    $serviceName = $pegaService.metadata.name
    $serviceType = $pegaService.spec.type
    
    Write-Host "Pega Platform Access:" -ForegroundColor Yellow
    Write-Host ""
    
    if ($serviceType -eq "LoadBalancer") {
        Write-Host "1. Via LoadBalancer (Docker Desktop):" -ForegroundColor Cyan
        Write-Host "   http://localhost/prweb" -ForegroundColor Green
        Write-Host "   or" -ForegroundColor Gray
        Write-Host "   http://localhost:80/prweb" -ForegroundColor Green
    } elseif ($serviceType -eq "NodePort") {
        $nodePort = $pegaService.spec.ports[0].nodePort
        Write-Host "1. Via NodePort:" -ForegroundColor Cyan
        Write-Host "   http://localhost:$nodePort/prweb" -ForegroundColor Green
    } else {
        Write-Host "1. Service type is ClusterIP - use port forwarding" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "2. Via Port Forward:" -ForegroundColor Cyan
    Write-Host "   kubectl port-forward -n $NAMESPACE svc/$serviceName 8080:80" -ForegroundColor Gray
    Write-Host "   Then access: http://localhost:8080/prweb" -ForegroundColor Green
}

Write-Host ""
Write-Host "Default Credentials:" -ForegroundColor Yellow
Write-Host "  Username: administrator@pega.com" -ForegroundColor White
Write-Host "  Password: install (or as configured)" -ForegroundColor White
Write-Host ""

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Useful Commands" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Monitor pods:" -ForegroundColor Yellow
Write-Host "  kubectl get pods -n $NAMESPACE -w" -ForegroundColor Gray
Write-Host ""
Write-Host "View web tier logs:" -ForegroundColor Yellow
Write-Host "  kubectl logs -n $NAMESPACE -l app=pega,component=web -f" -ForegroundColor Gray
Write-Host ""
Write-Host "View installer logs:" -ForegroundColor Yellow
Write-Host "  kubectl logs -n $NAMESPACE -l job-name=pega-install -f" -ForegroundColor Gray
Write-Host ""
Write-Host "Access pod shell:" -ForegroundColor Yellow
Write-Host "  kubectl exec -it -n $NAMESPACE <pod-name> -- /bin/bash" -ForegroundColor Gray
Write-Host ""
Write-Host "Port forward to Pega service:" -ForegroundColor Yellow
Write-Host "  kubectl port-forward -n $NAMESPACE svc/$serviceName 8080:80" -ForegroundColor Gray
Write-Host ""
Write-Host "View all resources:" -ForegroundColor Yellow
Write-Host "  kubectl get all -n $NAMESPACE" -ForegroundColor Gray
Write-Host ""

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Health Checks" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Try to check health endpoint if service is ready
if ($webReady -gt 0) {
    Write-Host "Testing Pega health endpoint..." -ForegroundColor Yellow
    Write-Host "(This may take a moment if pods are still starting up)" -ForegroundColor Gray
    Write-Host ""
    
    try {
        # Start port-forward in background
        $job = Start-Job -ScriptBlock {
            param($ns, $svc)
            kubectl port-forward -n $ns svc/$svc 8080:80
        } -ArgumentList $NAMESPACE, $serviceName
        
        Start-Sleep -Seconds 5
        
        $response = Invoke-WebRequest -Uri "http://localhost:8080/prweb" -Method Head -TimeoutSec 5 -ErrorAction Stop
        if ($response.StatusCode -eq 200 -or $response.StatusCode -eq 302) {
            Write-Host "✓ Pega is responding to HTTP requests" -ForegroundColor Green
        }
        
        Stop-Job -Job $job
        Remove-Job -Job $job
    } catch {
        Write-Host "⨯ Pega is not responding yet (this is normal during startup)" -ForegroundColor Yellow
        try {
            Stop-Job -Job $job -ErrorAction SilentlyContinue
            Remove-Job -Job $job -ErrorAction SilentlyContinue
        } catch {}
    }
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Verification Complete" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "If pods are not ready, wait a few minutes and run this script again." -ForegroundColor Yellow
Write-Host "Installation can take 30-60 minutes for a complete deployment." -ForegroundColor Yellow
Write-Host ""
