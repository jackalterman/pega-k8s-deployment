# Pega 25.1 Deployment Checklist

## Pre-Deployment Checklist

### 1. System Requirements ✓
- [ ] CPU: 6+ cores available
- [ ] RAM: 16+ GB available
- [ ] Disk: 50+ GB free space
- [ ] OS: Linux, macOS, or Windows with WSL2

### 2. Software Installation ✓
- [ ] Docker installed and running (`docker --version`)
- [ ] Minikube installed (`minikube version`)
- [ ] kubectl installed (`kubectl version --client`)
- [ ] Helm 3 installed (`helm version`)

### 3. Pega Access ✓
- [ ] Pega Digital Software Delivery credentials obtained
- [ ] Access to download Pega Docker images verified
- [ ] Pega Community account (for support/docs)

### 4. Configuration Files ✓
- [ ] Downloaded/cloned this deployment package
- [ ] Made scripts executable (`chmod +x scripts/*.sh`)
- [ ] Reviewed `config/pega-minimal.yaml`
- [ ] Updated Pega Docker credentials in config file
- [ ] Verified database connection settings

---

## Deployment Checklist

### Phase 1: Cluster Setup
- [ ] Run `./01-setup-minikube.sh`
- [ ] Verify Minikube started successfully
- [ ] Check cluster info: `kubectl cluster-info`
- [ ] Verify nodes ready: `kubectl get nodes`

**Expected Result**: Minikube running with 6 CPUs, 16GB RAM

### Phase 2: Database Setup
- [ ] Run `./02-setup-database.sh`
- [ ] Verify PostgreSQL container running: `docker ps | grep pega-postgres`
- [ ] Test database connection: `docker exec pega-postgres pg_isready`
- [ ] Confirm database created: `pega`

**Expected Result**: PostgreSQL accessible on localhost:5432

### Phase 3: Configure Credentials
- [ ] Edit `config/pega-minimal.yaml`
- [ ] Add Pega Docker username
- [ ] Add Pega Docker password
- [ ] Verify JDBC URL: `jdbc:postgresql://host.minikube.internal:5432/pega`
- [ ] Save configuration file

**Expected Result**: All credentials properly configured

### Phase 4: Deploy Addons
- [ ] Run `./03-deploy-addons.sh`
- [ ] Wait for completion (~2-3 minutes)
- [ ] Check addon pods: `kubectl get pods -n pegaaddons`
- [ ] Verify Traefik running

**Expected Result**: All addon pods in Running state

### Phase 5: Deploy Backing Services (Optional)
- [ ] Run `./04-deploy-backingservices.sh`
- [ ] Wait for completion (~5-10 minutes)
- [ ] Check backing service pods: `kubectl get pods -n pegabackingservices`
- [ ] Verify SRS and Elasticsearch running

**Expected Result**: Search service operational

### Phase 6: Deploy Pega Platform
- [ ] Run `./05-deploy-pega.sh`
- [ ] Confirm deployment when prompted
- [ ] Monitor installation: `kubectl get pods -n pega -w`
- [ ] Wait for installation to complete (~30-45 minutes)
- [ ] Check installer logs: `kubectl logs -n pega -l job-name=pega-install -f`

**Expected Result**: Pega pods in Running state

### Phase 7: Verify Deployment
- [ ] Run `./06-verify-deployment.sh`
- [ ] Note the access URL provided
- [ ] Verify all pods are ready
- [ ] Check service endpoints

**Expected Result**: Access URL displayed, all services healthy

### Phase 8: Access Pega
- [ ] Open browser to provided URL
- [ ] Accept any security warnings (if HTTP)
- [ ] Enter credentials:
  - Username: `administrator@pega.com`
  - Password: `install`
- [ ] Verify Pega login successful
- [ ] Access Designer Studio

**Expected Result**: Pega Platform accessible and functional

---

## Post-Deployment Checklist

### Verification Steps
- [ ] All pods running: `kubectl get pods -n pega`
- [ ] Services accessible: `kubectl get svc -n pega`
- [ ] Pega UI responds to requests
- [ ] Can log in to Pega
- [ ] Designer Studio accessible
- [ ] No error messages in logs

### Performance Check
- [ ] Check resource usage: `kubectl top nodes`
- [ ] Check pod resources: `kubectl top pods -n pega`
- [ ] Verify response times acceptable
- [ ] No pods restarting continuously

### Documentation
- [ ] Bookmark access URL
- [ ] Save credentials securely
- [ ] Note any customizations made
- [ ] Document any issues encountered

---

## Troubleshooting Checklist

### If Pods Not Starting
- [ ] Check pod status: `kubectl get pods -n pega`
- [ ] Describe problematic pod: `kubectl describe pod <name> -n pega`
- [ ] Check pod logs: `kubectl logs <pod-name> -n pega`
- [ ] Verify resource availability: `kubectl top nodes`
- [ ] Check events: `kubectl get events -n pega --sort-by='.lastTimestamp'`

### If Database Connection Fails
- [ ] Verify PostgreSQL running: `docker ps | grep pega-postgres`
- [ ] Test database connectivity: `docker exec pega-postgres pg_isready`
- [ ] Check JDBC URL in config
- [ ] Verify database credentials
- [ ] Test connection from K8s: 
  ```bash
  kubectl run test --rm -it --image=postgres:14 -- \
    psql -h host.minikube.internal -U pega -d pega
  ```

### If Image Pull Fails
- [ ] Verify Docker credentials in config
- [ ] Test Docker login: `docker login pega-docker.downloads.pega.com`
- [ ] Check image pull secret: `kubectl get secret -n pega`
- [ ] Verify image names and tags
- [ ] Check network connectivity

### If Out of Resources
- [ ] Check current allocation: `minikube config view`
- [ ] Stop and delete Minikube: `minikube stop && minikube delete`
- [ ] Restart with more resources:
  ```bash
  minikube start --cpus 8 --memory 24576
  ```
- [ ] Redeploy components

### If Can't Access Pega UI
- [ ] Verify web tier pods running: `kubectl get pods -n pega -l component=web`
- [ ] Check service: `kubectl get svc -n pega`
- [ ] Try port-forward:
  ```bash
  kubectl port-forward -n pega svc/pega-web 8080:80
  ```
- [ ] Access via localhost: `http://localhost:8080/prweb`
- [ ] Check ingress: `kubectl get ingress -n pega`

---

## Cleanup Checklist

### Before Cleanup
- [ ] Backup any important data
- [ ] Export any configurations
- [ ] Document lessons learned
- [ ] Save any custom changes

### Cleanup Steps
- [ ] Run `./scripts/cleanup.sh`
- [ ] Confirm removal of Pega Platform
- [ ] Confirm removal of backing services
- [ ] Confirm removal of addons
- [ ] Confirm removal of PostgreSQL
- [ ] Confirm stop/delete Minikube cluster

### Verification
- [ ] All Helm releases removed: `helm list --all-namespaces`
- [ ] All namespaces deleted: `kubectl get namespaces`
- [ ] PostgreSQL container removed: `docker ps -a | grep pega`
- [ ] Minikube stopped: `minikube status`
- [ ] Disk space reclaimed

---

## Maintenance Checklist (Ongoing)

### Daily
- [ ] Check pod health: `kubectl get pods -n pega`
- [ ] Monitor resource usage: `kubectl top pods -n pega`
- [ ] Review logs for errors

### Weekly
- [ ] Check for Pega updates
- [ ] Review Helm chart updates
- [ ] Verify backups (if configured)
- [ ] Clean up old resources

### Monthly
- [ ] Update Minikube: `minikube update-check`
- [ ] Update kubectl: Check latest version
- [ ] Update Helm: `helm version`
- [ ] Review and update configurations

---

## Quick Reference Commands

### Status Checks
```bash
# Overall status
kubectl get all -n pega

# Pods only
kubectl get pods -n pega

# Watch pods
kubectl get pods -n pega -w

# Services
kubectl get svc -n pega
```

### Logs
```bash
# Web tier logs
kubectl logs -n pega -l app=pega,component=web -f

# Installer logs
kubectl logs -n pega -l job-name=pega-install -f

# Specific pod
kubectl logs <pod-name> -n pega
```

### Access
```bash
# Get URL
echo "http://$(minikube ip):30080/prweb"

# Port forward
kubectl port-forward -n pega svc/pega-web 8080:80
```

### Troubleshooting
```bash
# Describe pod
kubectl describe pod <pod-name> -n pega

# Get events
kubectl get events -n pega --sort-by='.lastTimestamp'

# Resource usage
kubectl top pods -n pega
kubectl top nodes
```

---

## Support Resources

- [ ] Bookmarked: [Pega Documentation](https://docs.pega.com/)
- [ ] Registered: [Pega Community](https://community.pega.com/)
- [ ] Noted: [Pega Support Portal](https://support.pega.com/)
- [ ] Referenced: [GitHub Helm Charts](https://github.com/pegasystems/pega-helm-charts)

---

## Notes Section

Use this space to track your deployment:

**Deployment Date**: _________________

**Minikube IP**: _________________

**Pega Version**: 25.1.0

**Any Issues Encountered**:
_______________________________________________________
_______________________________________________________
_______________________________________________________

**Custom Configurations**:
_______________________________________________________
_______________________________________________________
_______________________________________________________

**Access Information**:
- URL: _____________________
- Username: administrator@pega.com
- Password: _____________________

---

**Status**: 
- [ ] Pre-Deployment Complete
- [ ] Deployment In Progress
- [ ] Deployment Complete
- [ ] Verified and Operational
- [ ] Issues Resolved
- [ ] Ready for Development

---

**Last Updated**: [Date]
**Maintained By**: [Your Name]
