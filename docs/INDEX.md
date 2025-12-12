# 📚 Documentation Index - Pega 25.1 Deployment on Docker Desktop

## 🎯 Start Here

### New to This Package?
1. **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** ⭐ **START HERE** ⭐
   - 5-minute setup guide
   - Windows-optimized quick start
   - Step-by-step with screenshots references

### Need More Details?
2. **[README.md](README.md)** - Complete Docker Desktop deployment guide
   - System requirements
   - Detailed setup instructions
   - Troubleshooting
   - Configuration details

### Want a Summary?
3. **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Package overview
   - What's included
   - Docker Desktop vs Minikube
   - Key differences
   - File structure

## 📋 During Deployment

### Following a Checklist?
- **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Interactive checklist
  - Pre-deployment checks
  - Step-by-step deployment
  - Verification steps
  - Post-deployment tasks

### Need Quick Commands?
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Command cheat sheet
  - kubectl commands
  - Helm commands
  - Docker commands
  - Troubleshooting commands
  - Common scenarios

## 📂 Configuration Files

All in `config\` folder:

| File | Purpose | Must Edit? |
|------|---------|------------|
| **pega-minimal.yaml** | Main Pega configuration | ✅ YES - Add credentials |
| addons-minimal.yaml | Load balancer & metrics | ❌ No |
| backingservices-minimal.yaml | Search service | ❌ No |
| database-secret.yaml | DB credentials template | ❌ Optional |
| docker-registry-secret.yaml | Docker registry template | ❌ Optional |

## 🔧 Scripts

All in `scripts\` folder:

### PowerShell Scripts (Windows)
| Script | Purpose | When to Run |
|--------|---------|-------------|
| **01-setup-docker-desktop.ps1** | Verify Docker Desktop | First (one-time) |
| **02-setup-database.ps1** | Setup PostgreSQL | Second (one-time) |
| **03-deploy-addons.ps1** | Deploy support services | Third |
| **04-deploy-backingservices.ps1** | Deploy search (optional) | Fourth (optional) |
| **05-deploy-pega.ps1** | Deploy Pega Platform | Fifth (main deployment) |
| **06-verify-deployment.ps1** | Verify & get access info | After deployment |
| **cleanup.ps1** | Remove everything | When cleaning up |

## 🎓 Learning Path

### 1. Absolute Beginner
```
1. QUICKSTART_WINDOWS.md (read first)
2. Follow the 6 PowerShell scripts in order
3. Use DEPLOYMENT_CHECKLIST.md to track progress
4. Reference QUICK_REFERENCE.md as needed
```

### 2. Some Kubernetes Experience
```
1. PROJECT_SUMMARY.md (understand the package)
2. README.md (skim for Docker Desktop specifics)
3. Edit config\pega-minimal.yaml
4. Run scripts 01-06
5. QUICK_REFERENCE.md for daily operations
```

### 3. Experienced / Troubleshooting
```
1. QUICK_REFERENCE.md (commands you need)
2. README.md → Troubleshooting section
3. Review script outputs
4. Check kubectl logs
```

## 🔍 Find Information By Topic

### Docker Desktop Setup
- **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → Step 1-3
- **[README.md](README.md)** → "Quick Start" section

### Database Configuration
- **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → Step 4 (script 02)
- **[README.md](README.md)** → "Database Setup" section
- **`config\pega-minimal.yaml`** → `global.jdbc` section

### Pega Credentials
- **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → Step 5 (before script 05)
- **`config\pega-minimal.yaml`** → `global.docker.registry` section

### Accessing Pega
- **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → Step 6
- **[README.md](README.md)** → "Verification & Access" section
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** → "Access URLs" section

### Troubleshooting
- **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → "Common Issues & Quick Fixes"
- **[README.md](README.md)** → "Troubleshooting" section
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** → "Common Troubleshooting Scenarios"

### Cleanup
- **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → "Clean Up When Done"
- **[README.md](README.md)** → "Cleanup" section
- **`scripts\cleanup.ps1`** → Run this script

### Commands Reference
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** → Everything you need
- kubectl commands
- Helm commands  
- Docker commands
- Debugging commands

### Resource Requirements
- **[README.md](README.md)** → "System Requirements" section
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** → "System Requirements" section

### Docker Desktop vs Minikube
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** → Comparison table
- **[README.md](README.md)** → "Why Docker Desktop?" section

## 🎯 Common Questions

### "Where do I start?"
→ **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)**

### "How do I configure credentials?"
→ Edit `config\pega-minimal.yaml`, search for `YOUR_PEGA_USERNAME`

### "What's the deployment URL?"
→ `http://localhost/prweb` (after deployment completes)

### "How long does deployment take?"
→ ~80 minutes total, ~17 minutes active work

### "Can I access from another computer?"
→ **[QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)** → "Pro Tips" → "Access from Other Devices"

### "Something went wrong, how do I troubleshoot?"
→ **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** → "Common Troubleshooting Scenarios"

### "How do I clean up?"
→ Run `scripts\cleanup.ps1`

### "Can I use Minikube instead?"
→ Yes, but you'll need different configuration (see README.md → "Alternative: Minikube")

## 📊 Document Types

### Quick Start Guides
- **QUICKSTART_WINDOWS.md** - Fast setup
- **README.md** - Section: "Quick Start"

### Reference Guides
- **QUICK_REFERENCE.md** - Commands and shortcuts
- **PROJECT_SUMMARY.md** - Package overview

### Checklists & Workflows
- **DEPLOYMENT_CHECKLIST.md** - Step-by-step tracking

### Complete Guides
- **README.md** - Everything about deployment
- **PROJECT_SUMMARY.md** - Everything about the package

## 🔄 Typical Usage Flow

```
Day 1 - Initial Setup:
1. Read QUICKSTART_WINDOWS.md
2. Install Docker Desktop
3. Run scripts 01-02
4. Edit config\pega-minimal.yaml
5. Run scripts 03-06
6. Access Pega

Day 2+ - Daily Use:
1. Reference QUICK_REFERENCE.md
2. Use kubectl/helm commands
3. Check logs as needed

When Issues Occur:
1. Check QUICKSTART_WINDOWS.md troubleshooting
2. Check README.md troubleshooting
3. Use QUICK_REFERENCE.md for debug commands

When Cleaning Up:
1. Run scripts\cleanup.ps1
2. Follow prompts
```

## 📝 Documentation Maintenance

### File Sizes (Approximate)
- QUICKSTART_WINDOWS.md: ~8KB
- README.md: ~13KB
- QUICK_REFERENCE.md: ~8KB
- PROJECT_SUMMARY.md: ~9KB
- DEPLOYMENT_CHECKLIST.md: ~9KB

### Last Updated
All documentation created: November 2024
Target Platform: Pega Platform 25.1
Kubernetes: Docker Desktop built-in
OS: Windows 10/11 with WSL2

## 🎉 You're All Set!

Pick your starting point based on your experience:

- **New to everything**: [QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)
- **Need complete info**: [README.md](README.md)
- **Want quick commands**: [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
- **Following checklist**: [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)
- **Understanding package**: [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)

**Ready to deploy Pega 25.1? Start with QUICKSTART_WINDOWS.md! 🚀**
