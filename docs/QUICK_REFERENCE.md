# Pega Platform 25.1 - Quick Reference Guide

## Quick Start Commands

### 1. Initial Setup (Run Once)
```bash
cd pega-k8s-deployment/scripts
./01-setup-minikube.sh
./02-setup-database.sh
```

### 2. Configure Credentials
Edit `config/pega-minimal.yaml`:
- Add Pega Docker username/password
- Verify database connection details

### 3. Deploy Pega
```bash
./03-deploy-addons.sh
./04-deploy-backingservices.sh  # Optional
./05-deploy-pega.sh
```

### 4. Access Pega
```bash
# Get access URL
./06-verify-deployment.sh

# Or manually
echo "http://$(minikube ip):30080/prweb"
```

## Essential kubectl Commands

### Check Status
```bash
# All pods
kubectl get pods -n pega

# Specific pod details
kubectl describe pod <pod-name> -n pega

# Watch pods in real-time
kubectl get pods -n pega -w

# All resources
kubectl get all -n pega
```

### View Logs
```bash
# Web tier logs
kubectl logs -n pega -l app=pega,component=web -f

# Installation logs
kubectl logs -n pega -l job-name=pega-install -f

# Specific pod logs
kubectl logs <pod-name> -n pega

# Previous logs (if pod restarted)
kubectl logs <pod-name> -n pega --previous
```

### Debugging
```bash
# Get pod shell
kubectl exec -it <pod-name> -n pega -- /bin/bash

# Port forward to service
kubectl port-forward -n pega svc/pega-web 8080:80

# Check events
kubectl get events -n pega --sort-by='.lastTimestamp'

# Resource usage
kubectl top pods -n pega
kubectl top nodes
```

## Essential Helm Commands

### Manage Releases
```bash
# List all releases
helm list --all-namespaces

# Get release status
helm status pega-platform -n pega

# Get release values
helm get values pega-platform -n pega

# Upgrade release
helm upgrade pega-platform pega/pega \
  --namespace pega \
  --values config/pega-minimal.yaml
```

### Troubleshoot Releases
```bash
# Get release history
helm history pega-platform -n pega

# Rollback to previous version
helm rollback pega-platform -n pega

# Uninstall release
helm uninstall pega-platform -n pega
```

## Minikube Commands

### Cluster Management
```bash
# Start cluster
minikube start

# Stop cluster
minikube stop

# Delete cluster
minikube delete

# Get cluster IP
minikube ip

# SSH into node
minikube ssh

# Dashboard
minikube dashboard
```

### Resource Management
```bash
# Increase resources
minikube stop
minikube delete
minikube start --cpus 8 --memory 24576

# Check current config
minikube config view
```

## Database Commands

### PostgreSQL Container
```bash
# Check status
docker ps | grep pega-postgres

# Check if ready
docker exec pega-postgres pg_isready

# Connect to database
docker exec -it pega-postgres psql -U pega -d pega

# View logs
docker logs pega-postgres

# Restart container
docker restart pega-postgres
```

### SQL Queries (from within psql)
```sql
-- List schemas
\dn

-- List tables in rules schema
\dt rules.*

-- List tables in data schema
\dt data.*

-- Check table counts
SELECT schemaname, tablename 
FROM pg_tables 
WHERE schemaname IN ('rules', 'data');

-- Exit
\q
```

## Common Troubleshooting Scenarios

### Scenario 1: Pods in CrashLoopBackOff
```bash
# Check pod details
kubectl describe pod <pod-name> -n pega

# Check logs
kubectl logs <pod-name> -n pega

# Common causes:
# - Database connection issues
# - Image pull errors
# - Insufficient resources
# - Configuration errors
```

### Scenario 2: Installation Job Failed
```bash
# Check job status
kubectl describe job pega-install -n pega

# View installer logs
kubectl logs -n pega -l job-name=pega-install --tail=100

# Common causes:
# - Database connection failure
# - Incorrect JDBC URL
# - Insufficient database permissions
# - Network issues
```

### Scenario 3: Can't Access Pega UI
```bash
# Check web tier pods
kubectl get pods -n pega -l component=web

# Check service
kubectl get svc -n pega

# Test with port-forward
kubectl port-forward -n pega svc/pega-web 8080:80
# Then access: http://localhost:8080/prweb

# Check ingress
kubectl get ingress -n pega
```

### Scenario 4: Out of Memory
```bash
# Check resource usage
kubectl top nodes
kubectl top pods -n pega

# Solutions:
# 1. Increase Minikube memory
minikube stop
minikube delete  
minikube start --cpus 8 --memory 24576

# 2. Reduce Pega tier resources
# Edit config/pega-minimal.yaml and reduce memory/cpu

# 3. Disable optional tiers
# Comment out batch/stream tiers in config
```

## Access URLs

### Pega Application
```bash
# Via NodePort
http://$(minikube ip):30080/prweb

# Via Port Forward
kubectl port-forward -n pega svc/pega-web 8080:80
http://localhost:8080/prweb
```

### Kubernetes Dashboard
```bash
minikube dashboard
```

### Traefik Dashboard (if enabled)
```bash
kubectl port-forward -n pegaaddons svc/traefik 9000:9000
http://localhost:9000/dashboard/
```

## Default Credentials

### Pega Application
- **URL**: http://<minikube-ip>:30080/prweb
- **Username**: administrator@pega.com
- **Password**: install

### PostgreSQL
- **Host**: localhost (from host) / host.minikube.internal (from K8s)
- **Port**: 5432
- **Database**: pega
- **Username**: pega
- **Password**: pega

## Configuration File Locations

| File | Purpose |
|------|---------|
| `config/pega-minimal.yaml` | Main Pega configuration |
| `config/addons-minimal.yaml` | Load balancer, metrics |
| `config/backingservices-minimal.yaml` | Search service |
| `config/database-secret.yaml` | DB credentials |
| `config/docker-registry-secret.yaml` | Docker credentials |

## Useful Aliases (Optional)

Add to ~/.bashrc or ~/.zshrc:

```bash
# Kubectl shortcuts
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgpn='kubectl get pods -n pega'
alias kd='kubectl describe'
alias kl='kubectl logs'
alias kex='kubectl exec -it'

# Pega specific
alias pega-pods='kubectl get pods -n pega'
alias pega-logs='kubectl logs -n pega -l app=pega,component=web -f'
alias pega-url='echo "http://$(minikube ip):30080/prweb"'

# Minikube
alias mk='minikube'
alias mkip='minikube ip'
```

## Deployment Timeline

| Phase | Duration | Description |
|-------|----------|-------------|
| Minikube Start | 2-5 min | Cluster initialization |
| Database Setup | 1-2 min | PostgreSQL container |
| Addons Deploy | 2-3 min | Load balancer, metrics |
| Backing Services | 5-10 min | Search service, Elasticsearch |
| Pega Install | 30-45 min | Database schema installation |
| Pega Deploy | 10-15 min | Application deployment |
| **Total** | **~60 min** | Complete deployment |

## Resource Requirements by Component

| Component | CPU | Memory | Notes |
|-----------|-----|--------|-------|
| Pega Web Tier | 2-3 | 8-12Gi | Main application tier |
| Pega Batch Tier | 1-2 | 4-6Gi | Optional |
| Pega Stream Tier | 1 | 2-4Gi | Optional |
| Search (SRS) | 1 | 2-3Gi | If using backing services |
| Elasticsearch | 1 | 2Gi | If using backing services |
| Traefik | 0.5 | 500Mi | Load balancer |
| **Total (Minimal)** | **4-6** | **12-16Gi** | Web tier only |
| **Total (Full)** | **8-10** | **24-32Gi** | All tiers |

## Quick Cleanup

```bash
# Full cleanup
cd scripts && ./cleanup.sh

# Or manual
helm uninstall pega-platform -n pega
kubectl delete namespace pega pegaaddons pegabackingservices
docker stop pega-postgres && docker rm pega-postgres
minikube stop && minikube delete
```

## Support Resources

- **Documentation**: https://docs.pega.com/
- **Community**: https://community.pega.com/
- **Support**: https://support.pega.com/
- **Helm Charts**: https://github.com/pegasystems/pega-helm-charts

---

**Tip**: Keep this guide handy during deployment!
