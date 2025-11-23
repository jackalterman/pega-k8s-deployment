# Deployment Package Summary - Docker Desktop Edition

## 📦 What's Included

Complete deployment package for Pega Platform 25.1 on **Docker Desktop Kubernetes** (optimized for Windows/WSL).

### File Structure

```
C:\Users\jacka\dockerplayground\pega-k8s-deployment\
│
├── README.md                        # Main guide (Docker Desktop focused)
├── QUICKSTART_WINDOWS.md            # 5-minute Windows quick start
├── QUICK_REFERENCE.md               # Command cheat sheet
├── DEPLOYMENT_CHECKLIST.md          # Step-by-step checklist
├── PROJECT_SUMMARY.md               # This file
│
├── config\
│   ├── pega-minimal.yaml            # Main config (host.docker.internal, LoadBalancer)
│   ├── addons-minimal.yaml          # Load balancer config
│   ├── backingservices-minimal.yaml # Search service (hostpath storage)
│   ├── database-secret.yaml         # DB credentials template
│   └── docker-registry-secret.yaml  # Docker credentials template
│
└── scripts\
    ├── 01-setup-docker-desktop.ps1  # Verify Docker Desktop & Kubernetes
    ├── 02-setup-database.ps1        # Setup PostgreSQL container
    ├── 03-deploy-addons.ps1         # Deploy support services
    ├── 04-deploy-backingservices.ps1# Deploy SRS (optional)
    ├── 05-deploy-pega.ps1           # Deploy Pega Platform
    ├── 06-verify-deployment.ps1     # Verify & get access info
    └── cleanup.ps1                  # Remove everything
```

## 🎯 Key Features - Docker Desktop Edition

### Default Platform: Docker Desktop
- **Primary**: PowerShell scripts for Windows
- **Kubernetes**: Docker Desktop built-in K8s
- **Access**: `localhost` (no IP needed)
- **Service Type**: LoadBalancer (not NodePort)

### Docker Desktop Optimizations
1. **Database Connection**: `host.docker.internal:5432`
2. **Service Access**: LoadBalancer on `localhost`
3. **Storage**: `hostpath` storage class
4. **No VM**: Direct resource usage
5. **WSL2 Integration**: Seamless Windows/Linux hybrid

### Windows-First Approach
- PowerShell scripts (`.ps1`)
- Windows paths (`C:\Users\jacka\...`)
- Chocolatey installation instructions
- Docker Desktop troubleshooting
- WSL2 guidance

## 🚀 Quick Start (Windows)

```powershell
# 1. Setup Docker Desktop (verify)
cd C:\Users\jacka\dockerplayground\pega-k8s-deployment\scripts
.\01-setup-docker-desktop.ps1

# 2. Setup PostgreSQL
.\02-setup-database.ps1

# 3. Edit credentials
notepad ..\config\pega-minimal.yaml
# Update YOUR_PEGA_USERNAME and YOUR_PEGA_PASSWORD

# 4. Deploy
.\03-deploy-addons.ps1
.\04-deploy-backingservices.ps1  # Optional
.\05-deploy-pega.ps1

# 5. Access (after ~60 min)
# http://localhost/prweb
```

## 📊 Comparison: Docker Desktop vs Minikube

| Feature | Docker Desktop | Minikube |
|---------|---------------|----------|
| **Installation** | Built-in K8s | Separate install |
| **VM Required** | No | Yes |
| **Performance** | Better (native) | Good (VM) |
| **Kubernetes Enable** | One click | Command line |
| **Service Access** | localhost | minikube ip |
| **Service Type** | LoadBalancer | NodePort |
| **DB Host** | host.docker.internal | host.minikube.internal |
| **Storage Class** | hostpath | standard |
| **WSL2 Integration** | Yes | Limited |
| **Best For** | Windows/Mac dev | Linux/specific K8s versions |

## ⚙️ Configuration Highlights

### pega-minimal.yaml (Docker Desktop)
```yaml
global:
  jdbc:
    url: "jdbc:postgresql://host.docker.internal:5432/pega"
    # ↑ Uses host.docker.internal (not host.minikube.internal)

tier:
  - name: "web"
    service:
      type: "LoadBalancer"  # ← LoadBalancer (not NodePort)
      port: 80
      # No nodePort needed - accessible on localhost
```

### addons-minimal.yaml
```yaml
traefik:
  service:
    type: "LoadBalancer"  # ← Docker Desktop LoadBalancer support
    ports:
      web:
        port: 80  # Accessible at http://localhost
```

### backingservices-minimal.yaml
```yaml
elasticsearch:
  volumeClaimTemplate:
    storageClassName: "hostpath"  # ← Docker Desktop storage class
    # (Minikube uses "standard")
```

## 💻 System Requirements

### Docker Desktop Settings
- **CPUs**: 6 minimum (8 recommended)
- **Memory**: 16 GB minimum (20-24 GB recommended)
- **Disk**: 60 GB minimum
- **Kubernetes**: Enabled ✓

### Windows Requirements
- Windows 10/11 (64-bit)
- WSL2 installed
- Hyper-V or WSL2 backend
- PowerShell 5.1+

## 🔑 Key Differences from Minikube Guide

### 1. Database Connection
**Docker Desktop**: `host.docker.internal`
```yaml
url: "jdbc:postgresql://host.docker.internal:5432/pega"
```

**Minikube**: `host.minikube.internal`
```yaml
url: "jdbc:postgresql://host.minikube.internal:5432/pega"
```

### 2. Service Access
**Docker Desktop**: Direct localhost access
```powershell
# Access immediately
http://localhost/prweb
```

**Minikube**: Requires IP lookup
```bash
# Need to get IP first
minikube ip  # e.g., 192.168.49.2
http://192.168.49.2:30080/prweb
```

### 3. Service Type
**Docker Desktop**: LoadBalancer
```yaml
service:
  type: "LoadBalancer"
  port: 80
```

**Minikube**: NodePort
```yaml
service:
  type: "NodePort"
  port: 80
  nodePort: 30080
```

### 4. Storage Class
**Docker Desktop**: hostpath
```yaml
storageClassName: "hostpath"
```

**Minikube**: standard
```yaml
storageClassName: "standard"
```

## 📝 Default Credentials

### Pega Application
- **URL**: `http://localhost/prweb`
- **Username**: `administrator@pega.com`
- **Password**: `install`

### PostgreSQL
- **Host (Windows)**: `localhost`
- **Host (Kubernetes)**: `host.docker.internal`
- **Port**: `5432`
- **Database**: `pega`
- **Username**: `pega`
- **Password**: `pega`
- **JDBC URL**: `jdbc:postgresql://host.docker.internal:5432/pega`

## 🎓 What's Different in This Guide

### ✅ Updated for Docker Desktop
- All scripts in PowerShell (`.ps1`)
- Windows-specific troubleshooting
- Docker Desktop configuration steps
- LoadBalancer service types
- `host.docker.internal` database connection
- WSL2 integration guidance

### ✅ Windows-First Documentation
- Windows file paths
- PowerShell commands
- Chocolatey package manager
- Docker Desktop UI instructions
- WSL2 setup guide

### ✅ Simplified Access
- No need to find cluster IP
- Direct `localhost` access
- LoadBalancer "just works"
- Port forwarding as fallback only

## ⏱️ Deployment Timeline

| Phase | Duration | Active Time |
|-------|----------|-------------|
| Docker Desktop setup | 10 min | 5 min |
| Tool installation | 5 min | 5 min |
| Database setup | 2 min | 1 min |
| Credentials update | 2 min | 2 min |
| Deploy addons | 5 min | 1 min |
| Deploy backing services | 10 min | 1 min |
| Deploy Pega | 45 min | 2 min |
| **Total** | **~80 min** | **~17 min** |

## 🚨 Common Issues (Windows-Specific)

### Kubernetes Not Enabled
**Solution**: Docker Desktop → Settings → Kubernetes → Enable

### WSL2 Not Installed
**Solution**: `wsl --install` in PowerShell (Admin)

### Script Won't Run
**Solution**: `Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`

### Can't Access localhost
**Solution**: Verify LoadBalancer service with `kubectl get svc -n pega`

### Out of Resources
**Solution**: Docker Desktop → Settings → Resources → Increase Memory/CPU

## 📦 What You Need Before Starting

- [ ] Windows 10/11 (64-bit)
- [ ] 16GB+ RAM
- [ ] 60GB+ free disk space
- [ ] Docker Desktop installed
- [ ] Kubernetes enabled in Docker Desktop
- [ ] PowerShell
- [ ] Pega Digital Software Delivery credentials
- [ ] Internet connection for pulling images

## 🎯 Success Criteria

### After Deployment, You Should Have:
- ✅ Docker Desktop running with Kubernetes enabled
- ✅ PostgreSQL container running
- ✅ All Helm releases deployed successfully
- ✅ All pods in Running state
- ✅ Pega accessible at `http://localhost/prweb`
- ✅ Successful login to Pega
- ✅ Designer Studio accessible

## 📖 Documentation Files

1. **README.md** - Complete Docker Desktop guide
2. **QUICKSTART_WINDOWS.md** - 5-minute Windows setup
3. **QUICK_REFERENCE.md** - kubectl/helm commands
4. **DEPLOYMENT_CHECKLIST.md** - Step-by-step checklist
5. **This file** - Deployment package overview

## 🔄 Redeploy Instructions

After cleanup, redeployment is faster (~20-30 minutes) because:
- Images are cached
- Database container exists
- Docker Desktop resources allocated

```powershell
# Quick redeploy
.\cleanup.ps1
.\03-deploy-addons.ps1
.\04-deploy-backingservices.ps1
.\05-deploy-pega.ps1
```

## 📞 Getting Help

1. Check **QUICKSTART_WINDOWS.md** troubleshooting section
2. Review **README.md** for detailed instructions
3. See **QUICK_REFERENCE.md** for commands
4. Visit [Pega Community](https://community.pega.com/)
5. Contact [Pega Support](https://support.pega.com/)

---

## 🎉 You're Ready!

This package is complete and ready for deployment. Everything is optimized for Docker Desktop on Windows/WSL.

**Next Steps**:
1. Review **QUICKSTART_WINDOWS.md**
2. Configure Docker Desktop resources
3. Run the scripts in order
4. Access Pega at `http://localhost/prweb`

**Deployment Time**: ~80 minutes total, ~17 minutes active

**Happy Deploying! 🚀**
