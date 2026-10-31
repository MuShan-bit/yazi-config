# Quick deployment

From a clone of this repository:

```sh
./scripts/deploy.sh                 # macOS, Linux, WSL, or Git Bash
./scripts/deploy.sh --mode link     # keep the deployed files linked to the clone
./scripts/deploy.sh --profile work  # apply profiles/work/ as an overlay
./scripts/deploy.sh --install-yazi
./scripts/deploy.sh --dry-run
```

On native Windows PowerShell:

```powershell
.\scripts\deploy.ps1
.\scripts\deploy.ps1 -Mode link -Profile work
.\scripts\deploy.ps1 -InstallYazi
.\scripts\deploy.ps1 -DryRun
```

The scripts detect the platform's standard Yazi config directory, back up files before replacing them, and support `YAZI_PROFILE` / `YAZI_DEPLOY_MODE` environment variables. Add optional per-environment overrides under `profiles/<name>/`; files there are copied over the base configuration.
