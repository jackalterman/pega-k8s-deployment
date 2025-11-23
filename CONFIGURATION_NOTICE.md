# ⚠️ IMPORTANT: Configuration Files Updated

The values YAML files in the `config` folder have been updated to match the **official Pega Helm Charts structure** from:
https://github.com/pegasystems/pega-helm-charts

## What This Means

✅ **Better Compatibility**: Configurations now match official Pega charts exactly  
✅ **Easier Updates**: Future Helm chart upgrades will work seamlessly  
✅ **Official Support**: Pega support can easily understand your configuration  
✅ **Complete Options**: All configuration options available with examples  

## Before You Deploy

### 1. Update Your Credentials

**In `config\pega-minimal.yaml`**, find and update:
```yaml
docker:
  registry:
    username: "YOUR_PEGA_USERNAME"  # ← Change this
    password: "YOUR_PEGA_PASSWORD"  # ← Change this
```

### 2. Optional: Update SRS Image

**If deploying backing services**, update `config\backingservices-minimal.yaml`:
```yaml
srsRuntime:
  srsImage: "YOUR_SRS_IMAGE:TAG"  # ← Change this if using SRS
```

### 3. Deploy

Everything else is configured for Docker Desktop. Run the scripts:
```powershell
cd scripts
.\01-setup-docker-desktop.ps1
.\02-setup-database.ps1
.\03-deploy-addons.ps1
.\04-deploy-backingservices.ps1  # Optional
.\05-deploy-pega.ps1
```

## Documentation

- **Configuration Details**: See [CONFIG_UPDATES.md](CONFIG_UPDATES.md)
- **Full Deployment Guide**: See [README.md](README.md)
- **Quick Start**: See [QUICKSTART_WINDOWS.md](QUICKSTART_WINDOWS.md)

## Key Configuration Changes

| Setting | Old Value | New Value |
|---------|-----------|-----------|
| Structure | Custom | Official Pega format |
| All fields | Partial | Complete with all options |
| Comments | Basic | Detailed with examples |
| Compatibility | Good | Perfect match with official charts |

## Need Help?

1. Check [CONFIG_UPDATES.md](CONFIG_UPDATES.md) for detailed changes
2. Reference official charts: https://github.com/pegasystems/pega-helm-charts
3. See [README.md](README.md) for troubleshooting

**Your deployment will work better with these updated configurations!** 🎉
