# Quick Start Guide - Windows with Docker Desktop

## ⚡ 5-Minute Setup

### Prerequisites Check
- [ ] Windows 10/11 (64-bit)
- [ ] At least 16GB RAM
- [ ] 60GB free disk space

### Step 1: Install Docker Desktop (5 minutes)

1. Download: https://www.docker.com/products/docker-desktop/
2. Run installer
3. Restart computer when prompted
4. Open Docker Desktop
5. Complete setup wizard (choose WSL2 backend if asked)

### Step 2: Enable Kubernetes (2 minutes)

1. Click Docker Desktop system tray icon
2. Click Settings (gear icon)
3. Navigate to **Kubernetes** tab
4. Check **Enable Kubernetes**
5. Click **Apply & Restart**
6. Wait for green checkmark next to Kubernetes (2-3 minutes)

### Step 3: Configure Resources (2 minutes)

1. Still in Docker Desktop Settings
2. Navigate to **Resources** tab
3. Set CPUs to **6**
4. Set Memory to **16 GB**
5. Set Disk to **60 GB**
6. Click **Apply & Restart**

### Step 4: Install Tools (5 minutes)

**Option A: Using Chocolatey (Recommended)**
```powershell
# Open PowerShell as Administrator

# Install Chocolatey (if not installed)
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install tools
choco install kubernetes-cli -y
choco install kubernetes-helm -y

# Verify
kubectl version --client
helm version
```

**Option B: Manual Download**
- kubectl: https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/
- Helm: https://github.com/helm/helm/releases

### Step 5: Run Deployment (60 minutes total, 5 minutes active)

```powershell
# Navigate to deployment directory
cd C:\Users\jacka\dockerplayground\pega-k8s-deployment\scripts

# Run scripts in order
.\01-setup-docker-desktop.ps1     # 1 minute
.\02-setup-database.ps1           # 2 minutes

# IMPORTANT: Edit config file with your Pega credentials
notepad ..\config\pega-minimal.yaml
# Find and replace:
#   YOUR_PEGA_USERNAME → your actual username
#   YOUR_PEGA_PASSWORD → your actual password
# Save and close

.\03-deploy-addons.ps1            # 3-5 minutes
.\04-deploy-backingservices.ps1   # 5-10 minutes (optional, recommended)
.\05-deploy-pega.ps1              # 30-60 minutes
```

### Step 6: Access Pega

After deployment completes:

**URL**: http://localhost/prweb

**Login**:
- Username: `administrator@pega.com`
- Password: `install`

---

## 📋 Detailed Workflow

### Full Deployment Timeline

| Step | Duration | Can Work? |
|------|----------|-----------|
| Docker Desktop install | 5 min | No |
| Enable Kubernetes | 3 min | No |
| Install tools | 5 min | Yes |
| Run scripts 1-4 | 10 min | Yes (monitoring) |
| Pega deployment | 45 min | Yes (monitoring) |
| **Total** | **~70 min** | Mostly automated |

### What Each Script Does

**01-setup-docker-desktop.ps1**
- Verifies Docker Desktop is running
- Checks Kubernetes is enabled
- Confirms kubectl and Helm are installed
- Takes: ~1 minute

**02-setup-database.ps1**
- Creates PostgreSQL Docker container
- Sets up database and user
- Verifies connectivity
- Takes: ~2 minutes

**03-deploy-addons.ps1**
- Deploys load balancer (Traefik)
- Deploys metrics server
- Takes: ~3-5 minutes

**04-deploy-backingservices.ps1** *(Optional)*
- Deploys Elasticsearch
- Deploys Search and Reporting Service
- Takes: ~5-10 minutes

**05-deploy-pega.ps1**
- Pulls Pega Docker images
- Runs database installation
- Deploys Pega tiers
- Takes: ~30-60 minutes

**06-verify-deployment.ps1**
- Checks deployment status
- Provides access URLs
- Verifies health
- Takes: ~1 minute

---

## 🚨 Common Issues & Quick Fixes

### Issue: Kubernetes Won't Enable
**Error**: Kubernetes fails to start in Docker Desktop

**Fix**:
1. Open Docker Desktop
2. Go to Troubleshoot → Reset Kubernetes Cluster
3. Wait for reset to complete
4. Re-enable Kubernetes

### Issue: Script Won't Run
**Error**: `File cannot be loaded because running scripts is disabled`

**Fix**:
```powershell
# In PowerShell as Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Issue: Can't Access http://localhost/prweb
**Error**: Page not loading

**Fix**:
```powershell
# Check if pods are running
kubectl get pods -n pega

# If Running, wait a few more minutes (pods take time to start)

# Alternative access method
kubectl port-forward -n pega svc/pega-web 8080:80
# Then try: http://localhost:8080/prweb
```

### Issue: Database Connection Failed
**Error**: Pega can't connect to PostgreSQL

**Fix**:
```powershell
# Verify PostgreSQL is running
docker ps | findstr pega-postgres

# If not running, restart it
docker start pega-postgres

# Test connection
docker exec pega-postgres pg_isready
```

### Issue: Out of Memory
**Error**: Pods show `OOMKilled` or `Evicted`

**Fix**:
1. Docker Desktop → Settings → Resources
2. Increase Memory to 20-24 GB
3. Increase CPUs to 8 if possible
4. Apply & Restart
5. Redeploy: `.\05-deploy-pega.ps1`

---

## 💡 Pro Tips

### Monitor Deployment Progress

```powershell
# Watch pods in real-time
kubectl get pods -n pega -w

# Check installer logs
kubectl logs -n pega -l job-name=pega-install -f

# Check web tier logs
kubectl logs -n pega -l app=pega,component=web -f
```

### Speed Up Next Deployment

Images are cached, so re-deployments are faster:
```powershell
# Clean up
.\cleanup.ps1

# Redeploy (much faster - ~15-20 minutes)
.\03-deploy-addons.ps1
.\04-deploy-backingservices.ps1
.\05-deploy-pega.ps1
```

### Access from Other Devices

By default, Pega is only accessible from `localhost`. To access from other devices:

```powershell
# Option 1: Use your computer's IP
# Pega will be at: http://YOUR_IP/prweb

# Find your IP
ipconfig | findstr IPv4

# Option 2: Use port forwarding (more secure)
kubectl port-forward -n pega svc/pega-web 8080:80 --address=0.0.0.0
# Access from any device: http://YOUR_IP:8080/prweb
```

---

## 🎯 Next Steps After Deployment

### Verify Everything Works

1. Access http://localhost/prweb
2. Log in with `administrator@pega.com` / `install`
3. Navigate to Designer Studio
4. Create a test application
5. Verify database connectivity

### Explore Pega

- **Designer Studio**: Application development
- **Admin Studio**: System administration
- **Dev Studio**: Advanced configuration
- **App Studio**: Low-code development

### Learn kubectl Commands

```powershell
# View all resources
kubectl get all -n pega

# Describe a pod
kubectl describe pod <pod-name> -n pega

# Get pod logs
kubectl logs <pod-name> -n pega

# Shell into a pod
kubectl exec -it <pod-name> -n pega -- /bin/bash

# View events
kubectl get events -n pega --sort-by='.lastTimestamp'
```

### Bookmark These

- [Pega Community](https://community.pega.com/)
- [Pega Documentation](https://docs.pega.com/)
- [Quick Reference Guide](QUICK_REFERENCE.md)
- [Deployment Checklist](DEPLOYMENT_CHECKLIST.md)

---

## 🗑️ Clean Up When Done

```powershell
# Remove everything
cd C:\Users\jacka\dockerplayground\pega-k8s-deployment\scripts
.\cleanup.ps1

# This removes:
# - All Pega deployments
# - PostgreSQL container
# - Docker volumes
# - Kubernetes namespaces
```

---

## 📞 Need Help?

1. Check [Troubleshooting](#-common-issues--quick-fixes) section above
2. Review full [README.md](README.md)
3. Check [Pega Community](https://community.pega.com/)
4. Contact [Pega Support](https://support.pega.com/)

---

## ✅ Checklist

Before starting:
- [ ] Windows 10/11 Pro/Enterprise (for Hyper-V) or Home with WSL2
- [ ] 16GB+ RAM available
- [ ] 60GB+ disk space free
- [ ] Pega Digital Software Delivery credentials ready
- [ ] PowerShell available
- [ ] Administrator access

After setup:
- [ ] Docker Desktop running with green indicators
- [ ] Kubernetes enabled and running
- [ ] kubectl and helm commands work
- [ ] PostgreSQL container running
- [ ] Pega credentials updated in config
- [ ] All scripts completed successfully
- [ ] Can access http://localhost/prweb
- [ ] Can log in to Pega

---

**Estimated Total Time**: 70-90 minutes  
**Active Time**: ~15 minutes  
**Automated Time**: ~60 minutes

**Let's get started! 🚀**
