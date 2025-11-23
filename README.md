# Pega Platform 25.1 - Local Deployment with Docker Desktop

Complete deployment package for running Pega Platform 25.1 on Docker Desktop Kubernetes (Windows/WSL, macOS, Linux).

## 📋 Table of Contents

- [Overview](#overview)
- [Why Docker Desktop?](#why-docker-desktop)
- [System Requirements](#system-requirements)
- [Quick Start](#quick-start)
- [Detailed Setup](#detailed-setup)
- [Troubleshooting](#troubleshooting)
- [Alternative: Minikube](#alternative-minikube)

## 🎯 Overview

This repository provides everything needed to deploy Pega Platform 25.1 locally using **Docker Desktop Kubernetes** - the recommended approach for Windows and WSL users. It includes:

- Pre-configured Helm values files optimized for Docker Desktop
- Automated PowerShell and Bash deployment scripts
- PostgreSQL database setup
- Complete documentation

**Deployment Architecture:**
```
┌─────────────────────────────────────────┐
│   Docker Desktop Kubernetes Cluster     │
│                                         │
│  ┌────────────┐  ┌──────────────────┐  │
│  │  Addons    │  │  Backing Services│  │
│  │  Namespace │  │  Namespace       │  │
│  │            │  │                  │  │
│  │ - Traefik  │  │ - SRS            │  │
│  │ - Metrics  │  │ - Elasticsearch  │  │
│  └────────────┘  └──────────────────┘  │
│                                         │
│  ┌──────────────────────────────────┐  │
│  │  Pega Namespace                  │  │
│  │                                  │  │
│  │  ┌──────┐  ┌───────┐  ┌───────┐ │  │
│  │  │ Web  │  │Batch* │  │Stream*│ │  │
│  │  │ Tier │  │ Tier  │  │ Tier  │ │  │
│  │  └──────┘  └───────┘  └───────┘ │  │
│  └──────────────────────────────────┘  │
└─────────────────────────────────────────┘
          │
          ↓
┌─────────────────────┐
│  PostgreSQL         │
│  (Docker Container) │
└─────────────────────┘

* Optional for minimal deployment
```

## ✨ Why Docker Desktop?

### Advantages over Minikube

1. **Native Integration**: Built-in Kubernetes, no separate VM needed
2. **Better Performance**: Direct resource access on Windows/Mac
3. **Simpler Setup**: One-click Kubernetes enablement
4. **LoadBalancer Support**: Access services on `localhost` directly
5. **WSL2 Integration**: Seamless Windows/Linux hybrid workflows
6. **Official Support**: Maintained by Docker, Inc.

### When to Use Minikube Instead

- Need specific Kubernetes versions
- Want node-level control
- Testing multi-node scenarios
- See [Alternative: Minikube](#alternative-minikube) section

## 💻 System Requirements

### Minimum Requirements
- **CPU**: 4 cores (6-8 recommended)
- **RAM**: 12 GB (16GB+ recommended)
- **Disk**: 50 GB free space
- **OS**: Windows 10/11 with WSL2, macOS, or Linux

### Recommended for Better Performance
- **CPU**: 8+ cores
- **RAM**: 24 GB
- **Disk**: 100 GB SSD

### Required Software
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (v4.0+)
- [kubectl](https://kubernetes.io/docs/tasks/tools/) (v1.25+)
- [Helm 3](https://helm.sh/docs/intro/install/) (v3.8+)
- [WSL2](https://docs.microsoft.com/en-us/windows/wsl/install) (Windows users)
- [PowerShell](https://docs.microsoft.com/en-us/powershell/) (Windows) or Bash (Linux/macOS)

### Required Access
- Pega Digital Software Delivery credentials
- Access to download Pega Docker images

## 🚀 Quick Start

### 1. Install Docker Desktop

#### Windows
1. Download [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop/)
2. Install with WSL2 backend
3. **Enable Kubernetes**:
   - Open Docker Desktop
   - Settings → Kubernetes
   - Check "Enable Kubernetes"
   - Click "Apply & Restart"
4. Wait for green Kubernetes indicator

#### macOS/Linux
1. Download and install Docker Desktop
2. Enable Kubernetes in Settings
3. Wait for Kubernetes to start

### 2. Configure Docker Desktop Resources

1. Open Docker Desktop
2. Go to **Settings → Resources**
3. Set:
   - **CPUs**: 6 (minimum)
   - **Memory**: 16 GB (minimum)
   - **Disk**: 60 GB (minimum)
4. Click **Apply & Restart**

### 3. Install Tools

#### Windows (PowerShell as Administrator)
```powershell
# Install kubectl
choco install kubernetes-cli

# Install Helm
choco install kubernetes-helm

# Verify installations
kubectl version --client
helm version
docker --version
```

#### macOS
```bash
brew install kubectl helm
```

#### Linux/WSL
```bash
# kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/

# Helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

### 4. Run Deployment Scripts

#### Windows (PowerShell)
```powershell
# Navigate to scripts directory
cd C:\Users\jacka\dockerplayground\pega-k8s-deployment\scripts

# 1. Verify Docker Desktop and Kubernetes
.\01-setup-docker-desktop.ps1

# 2. Setup PostgreSQL database
.\02-setup-database.ps1

# 3. Update Pega credentials
# Edit: C:\Users\jacka\dockerplayground\pega-k8s-deployment\config\pega-minimal.yaml
# Replace YOUR_PEGA_USERNAME and YOUR_PEGA_PASSWORD

# 4. Deploy components
.\03-deploy-addons.ps1
.\04-deploy-backingservices.ps1  # Optional
.\05-deploy-pega.ps1

# 5. Verify and access
.\06-verify-deployment.ps1
```

#### Linux/macOS/WSL (Bash)
```bash
# Navigate to scripts directory
cd ~/pega-deployment/scripts

# Make scripts executable
chmod +x *.sh

# 1. Verify Docker Desktop and Kubernetes
./01-setup-docker-desktop.sh

# 2. Setup PostgreSQL database
./02-setup-database.sh

# 3. Update Pega credentials
# Edit: config/pega-minimal.yaml
# Replace YOUR_PEGA_USERNAME and YOUR_PEGA_PASSWORD

# 4. Deploy components
./03-deploy-addons.sh
./04-deploy-backingservices.sh  # Optional
./05-deploy-pega.sh

# 6. Verify and access
./06-verify-deployment.sh
```

### 5. Access Pega

After deployment completes (30-60 minutes):

**URL**: `http://localhost/prweb`

**Credentials**:
- Username: `administrator@pega.com`
- Password: `install`

## 📚 Detailed Setup

### Docker Desktop Configuration

#### Enable Kubernetes
1. Open Docker Desktop
2. Click Settings (gear icon)
3. Navigate to **Kubernetes**
4. Check **Enable Kubernetes**
5. Click **Apply & Restart**
6. Wait for green indicator (bottom-left)

#### WSL Integration (Windows)
1. Settings → Resources → WSL Integration
2. Enable integration for your WSL distributions
3. Apply & Restart

#### Resource Allocation
1. Settings → Resources
2. Adjust sliders:
   - **CPUs**: At least 6
   - **Memory**: At least 16 GB
   - **Disk**: At least 60 GB
3. Apply & Restart

### Database Setup

The `02-setup-database.ps1` script creates a PostgreSQL container that's accessible from both Windows and Kubernetes:

**From Windows**: `localhost:5432`  
**From Kubernetes**: `host.docker.internal:5432`

The configuration file `pega-minimal.yaml` is already set to use `host.docker.internal`.

### Configuration Files

All configuration files are in the `config` folder:

1. **pega-minimal.yaml** - Main Pega configuration
   - **MUST UPDATE**: Docker registry credentials
   - Pre-configured for Docker Desktop (`host.docker.internal`)
   - Service type: `LoadBalancer` (works on `localhost`)

2. **addons-minimal.yaml** - Supporting services
   - Load balancer (Traefik)
   - Metrics server

3. **backingservices-minimal.yaml** - Search services
   - Search and Reporting Service (SRS)
   - Elasticsearch

### Directory Structure

```
C:\Users\jacka\dockerplayground\pega-k8s-deployment\
├── README.md                      # This file
├── QUICK_REFERENCE.md             # Command cheat sheet
├── DEPLOYMENT_CHECKLIST.md        # Step-by-step checklist
├── PROJECT_SUMMARY.md             # Overview
├── config\
│   ├── pega-minimal.yaml          # ⚠️ EDIT THIS - Add your credentials
│   ├── addons-minimal.yaml
│   ├── backingservices-minimal.yaml
│   ├── database-secret.yaml
│   └── docker-registry-secret.yaml
└── scripts\
    ├── *.ps1                      # PowerShell scripts (Windows)
    └── *.sh                       # Bash scripts (Linux/macOS/WSL)
```

## 🔧 Troubleshooting

### Common Issues

#### 1. Kubernetes Not Enabled
**Symptom**: `kubectl` commands fail  
**Solution**:
1. Open Docker Desktop
2. Settings → Kubernetes
3. Enable Kubernetes
4. Apply & Restart
5. Wait for green indicator

#### 2. Database Connection Failed
**Symptom**: Pods can't connect to PostgreSQL  
**Solution**:
```powershell
# Verify PostgreSQL is running
docker ps | findstr pega-postgres

# Test connection
docker exec pega-postgres pg_isready

# If using Windows, ensure host.docker.internal works
# (It's built into Docker Desktop)
```

#### 3. Can't Access Pega on localhost
**Symptom**: `http://localhost/prweb` doesn't work  
**Solutions**:
```powershell
# Check service type
kubectl get svc -n pega

# Should show LoadBalancer type

# Alternative: Use port forwarding
kubectl port-forward -n pega svc/pega-web 8080:80
# Then access: http://localhost:8080/prweb
```

#### 4. Pods Pending/Insufficient Resources
**Symptom**: Pods stuck in Pending state  
**Solution**:
1. Open Docker Desktop
2. Settings → Resources
3. Increase Memory to 20-24 GB
4. Increase CPUs to 8
5. Apply & Restart

#### 5. Image Pull Errors
**Symptom**: `ImagePullBackOff` errors  
**Solution**:
```powershell
# Verify Docker login
docker login pega-docker.downloads.pega.com

# Pull images manually
docker pull pega-docker.downloads.pega.com/platform/pega:25.1.0

# Check if image exists
docker images | findstr pega
```

### Windows-Specific Issues

#### WSL2 Not Installed
```powershell
# Install WSL2
wsl --install

# Set as default
wsl --set-default-version 2

# Restart Docker Desktop
```

#### Hyper-V Conflicts
- Ensure Hyper-V is enabled (Windows Pro/Enterprise)
- Docker Desktop requires Hyper-V or WSL2 backend
- VirtualBox and VMware may conflict

#### PowerShell Execution Policy
```powershell
# If scripts won't run
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Log Collection

```powershell
# Collect all Pega logs
kubectl logs -n pega --all-containers=true --selector=app=pega > pega-logs.txt

# Get cluster info
kubectl cluster-info dump > cluster-info.txt

# Get events
kubectl get events -n pega --sort-by='.lastTimestamp' > events.txt
```

## 🗑️ Cleanup

### Remove Everything

#### Windows (PowerShell)
```powershell
cd C:\Users\jacka\dockerplayground\pega-k8s-deployment\scripts
.\cleanup.ps1
```

#### Linux/macOS/WSL
```bash
cd ~/pega-deployment/scripts
./cleanup.sh
```

### Manual Cleanup

```powershell
# Uninstall Helm releases
helm uninstall pega-platform -n pega
helm uninstall pega-backing -n pegabackingservices
helm uninstall pega-addons -n pegaaddons

# Delete namespaces
kubectl delete namespace pega pegaaddons pegabackingservices

# Remove PostgreSQL
docker stop pega-postgres
docker rm pega-postgres
docker volume rm pega-postgres-data
```

## 📖 Alternative: Minikube

If you prefer Minikube over Docker Desktop, see the separate Minikube guide:

[MINIKUBE_GUIDE.md](./MINIKUBE_GUIDE.md)

Key differences:
- Runs in separate VM
- Uses NodePort instead of LoadBalancer
- Access via `minikube ip` instead of `localhost`
- Database uses `host.minikube.internal`

## 📊 Resource Usage

### Docker Desktop (Minimal Setup)
- **CPUs**: 6
- **Memory**: 16 GB
- **Disk**: 60 GB

### Components
| Component | CPU | Memory |
|-----------|-----|--------|
| Pega Web Tier | 2 | 8 GB |
| PostgreSQL | 0.5 | 2 GB |
| Addons | 0.5 | 1 GB |
| Search (optional) | 1 | 3 GB |
| **Total** | **4-6** | **12-16 GB** |

## 📝 Configuration Notes

### Key Differences from Minikube

1. **Database Host**: `host.docker.internal` (not `host.minikube.internal`)
2. **Service Type**: `LoadBalancer` (not `NodePort`)
3. **Access URL**: `http://localhost/prweb` (not `minikube ip`)
4. **Storage**: `hostpath` storage class

### Default Credentials

**Pega**:
- URL: `http://localhost/prweb`
- Username: `administrator@pega.com`
- Password: `install`

**PostgreSQL**:
- Host: `localhost` (Windows) / `host.docker.internal` (K8s)
- Port: `5432`
- Database: `pega`
- Username: `pega`
- Password: `pega`

## 🎓 Additional Resources

- [Docker Desktop Documentation](https://docs.docker.com/desktop/)
- [Pega Helm Charts](https://github.com/pegasystems/pega-helm-charts)
- [Pega Platform Docs](https://docs.pega.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

## 📞 Support

- **Pega Community**: https://community.pega.com/
- **Pega Support**: https://support.pega.com/
- **Docker Desktop**: https://docs.docker.com/desktop/support/

---

**Ready to Deploy?**
1. Configure Docker Desktop resources
2. Run setup scripts
3. Update `config\pega-minimal.yaml` with credentials
4. Deploy and wait ~60 minutes
5. Access at `http://localhost/prweb`

**Happy Deploying! 🚀**
