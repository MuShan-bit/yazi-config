# Yazi configuration

Personal Yazi configuration with custom Mushan and Mushan Light flavors, Dracula flavor dependencies, and mouse-enabled pane resizing.

## Quick deploy

Unix systems (macOS, Linux, WSL, Git Bash):

```sh
./scripts/deploy.sh
```

Native Windows PowerShell:

```powershell
.\scripts\deploy.ps1
```

Both scripts detect the platform config path, back up files before replacement, support `--mode link`, and can apply an environment overlay with `--profile <name>`. See [scripts/README.md](scripts/README.md) for options.
