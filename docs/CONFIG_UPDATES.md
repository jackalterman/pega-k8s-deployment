# Configuration Files Update Summary

## 🎯 What Changed

All three values YAML files have been updated to match the **official Pega Helm Charts structure** from the GitHub repository:
- https://github.com/pegasystems/pega-helm-charts

## 📝 Updated Files

### 1. pega-minimal.yaml
**Based on**: `charts/pega/values.yaml`

**Key improvements**:
- ✅ Proper structure matching official Pega charts
- ✅ All required fields with correct names
- ✅ Installer configuration section
- ✅ Proper tier structure with all probe configurations
- ✅ Utility images configuration
- ✅ Hazelcast, Stream, Cassandra sections
- ✅ RASP, monitoring, and upgrade sections
- ✅ Service configuration with proper defaults

**Docker Desktop specific settings**:
```yaml
# Database connection
jdbc:
  url: "jdbc:postgresql://host.docker.internal:5432/pega"

# Service type for localhost access
tier:
  - name: "web"
    service:
      serviceType: "LoadBalancer"  # Enables localhost access
```

### 2. addons-minimal.yaml
**Based on**: `charts/addons/values.yaml`

**Key improvements**:
- ✅ Traefik configuration with all standard options
- ✅ EFK stack configuration (disabled by default)
- ✅ Metrics-server with proper args
- ✅ Cloud provider configs (AWS, Azure) for reference
- ✅ Prometheus and Grafana sections

**Docker Desktop specific settings**:
```yaml
# Traefik with LoadBalancer
traefik:
  service:
    type: "LoadBalancer"  # For localhost access

# Metrics server enabled
metrics-server:
  enabled: true
```

### 3. backingservices-minimal.yaml
**Based on**: `charts/backingservices/values.yaml`

**Key improvements**:
- ✅ Proper SRS configuration structure
- ✅ SRS runtime configuration with all env vars
- ✅ SRS storage configuration
- ✅ Elasticsearch configuration matching Elastic Helm charts
- ✅ Kibana optional configuration
- ✅ Proper image references

**Docker Desktop specific settings**:
```yaml
# Elasticsearch storage
elasticsearch:
  volumeClaimTemplate:
    storageClassName: "hostpath"  # Docker Desktop default

# Elasticsearch version for K8s 1.25+
elasticsearch:
  imageTag: "7.17.3"
```

## 🔑 Critical Updates Required

### Before Deployment, Update These Values:

#### In `pega-minimal.yaml`:

```yaml
# Line 23-26: Docker registry credentials
docker:
  registry:
    username: "YOUR_PEGA_USERNAME"  # ← CHANGE THIS
    password: "YOUR_PEGA_PASSWORD"  # ← CHANGE THIS
```

#### In `backingservices-minimal.yaml` (if using SRS):

```yaml
# Line 24-26: SRS image
srsRuntime:
  srsImage: "YOUR_SRS_IMAGE:TAG"  # ← CHANGE THIS if using SRS
```

## ✅ What Works Out of the Box

### pega-minimal.yaml
- ✅ Database connection (`host.docker.internal`)
- ✅ LoadBalancer service (localhost access)
- ✅ Single web tier configuration
- ✅ Installer configuration
- ✅ Resource allocations
- ✅ Probes and health checks

### addons-minimal.yaml
- ✅ Traefik enabled
- ✅ Metrics-server enabled
- ✅ EFK stack disabled (saves resources)
- ✅ All cloud provider configs disabled

### backingservices-minimal.yaml
- ✅ SRS configuration
- ✅ Internal Elasticsearch
- ✅ Kibana disabled (can be enabled for debugging)
- ✅ Docker Desktop storage class

## 🚀 Deployment Workflow

### 1. Update Credentials
```powershell
# Edit pega-minimal.yaml
notepad config\pega-minimal.yaml
# Update YOUR_PEGA_USERNAME and YOUR_PEGA_PASSWORD
```

### 2. Deploy in Order
```powershell
cd scripts

# 1. Setup
.\01-setup-docker-desktop.ps1
.\02-setup-database.ps1

# 2. Deploy (with updated configs)
.\03-deploy-addons.ps1           # Uses addons-minimal.yaml
.\04-deploy-backingservices.ps1  # Uses backingservices-minimal.yaml
.\05-deploy-pega.ps1              # Uses pega-minimal.yaml
```

## 📊 Configuration Comparison

### Before (Custom Structure)
```yaml
# Old structure
global:
  actions:
    execute: "install-deploy"
  jdbc:
    databaseType: "postgres"
  # ... different naming
```

### After (Official Structure)
```yaml
# Official Pega structure
provider: "k8s"
actions:
  execute: "install-deploy"
jdbc:
  databaseType: "postgres"
# ... matches official charts
```

## 🎯 Benefits of Updated Structure

### 1. **Official Compatibility**
- Matches Pega's official Helm charts exactly
- Easy to reference official documentation
- Future Helm chart updates will work seamlessly

### 2. **Complete Configuration**
- All configuration options available
- Commented examples for optional features
- Clear structure for customization

### 3. **Better Documentation**
- Each section has clear purpose
- Comments explain what each setting does
- Links to official charts

### 4. **Easier Troubleshooting**
- Can compare directly with official examples
- Pega support can easily understand your config
- Community help more accessible

### 5. **Upgrade Path**
- Upgrading Pega versions easier
- Can use official upgrade guides
- Configuration migration straightforward

## 📖 Reference Documentation

### Official Chart Documentation
- **Pega Chart**: https://github.com/pegasystems/pega-helm-charts/tree/master/charts/pega
- **Addons Chart**: https://github.com/pegasystems/pega-helm-charts/tree/master/charts/addons
- **Backing Services**: https://github.com/pegasystems/pega-helm-charts/tree/master/charts/backingservices

### Values Files
- **Pega values.yaml**: https://github.com/pegasystems/pega-helm-charts/blob/master/charts/pega/values.yaml
- **Addons values.yaml**: https://github.com/pegasystems/pega-helm-charts/blob/master/charts/addons/values.yaml
- **Backing Services values.yaml**: https://github.com/pegasystems/pega-helm-charts/blob/master/charts/backingservices/values.yaml

## 🔧 Customization Examples

### Enable Batch Tier
In `pega-minimal.yaml`, uncomment:
```yaml
tier:
  # ... web tier ...
  
  # Uncomment this section:
  - name: "batch"
    nodeType: "BackgroundProcessing,Search,Batch,RealTime,Custom1,Custom2,Custom3,Custom4,Custom5,BIX"
    replicas: 1
    resources:
      requests:
        cpu: 1
        memory: "2Gi"
```

### Enable EFK Logging
In `addons-minimal.yaml`:
```yaml
# Change this line:
deploy_efk: &deploy_efk true  # Changed from false
```

### Enable Kibana for Debugging
In `backingservices-minimal.yaml`:
```yaml
kibana:
  enabled: true  # Changed from false
  imageTag: "7.17.3"
  service:
    type: "LoadBalancer"
```

## ⚠️ Important Notes

### 1. SRS Image
The `backingservices-minimal.yaml` requires an SRS image reference. Options:
- **Skip backing services**: Comment out script 04, use internal search
- **Provide SRS image**: Update `srsRuntime.srsImage` with your SRS image

### 2. Storage Classes
- Docker Desktop uses `hostpath` storage class
- Minikube uses `standard` storage class
- Cloud providers have their own (gp2, standard-rwo, etc.)

### 3. Service Types
- Docker Desktop: Use `LoadBalancer` for localhost access
- Minikube: Use `NodePort` with minikube ip
- Cloud: Use `LoadBalancer` with cloud load balancer

## ✅ Validation Checklist

Before deploying, verify:
- [ ] Docker registry credentials updated in `pega-minimal.yaml`
- [ ] Database URL uses `host.docker.internal`
- [ ] Service type is `LoadBalancer`
- [ ] Storage class is `hostpath` (Elasticsearch)
- [ ] Image tags are correct (25.1.0)
- [ ] Resource allocations fit your system (16GB RAM minimum)

## 🎉 Summary

The configuration files are now:
1. ✅ **Official Structure**: Match Pega Helm charts exactly
2. ✅ **Docker Desktop Ready**: Optimized for localhost deployment
3. ✅ **Fully Commented**: Clear explanation of each setting
4. ✅ **Production-Based**: Can scale to production with modifications
5. ✅ **Easy to Customize**: Uncomment sections to enable features

**Ready to deploy!** Just update your credentials and run the scripts.
