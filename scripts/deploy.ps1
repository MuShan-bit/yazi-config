param(
  [string]$Source = (Split-Path -Parent $PSScriptRoot),
  [string]$Target = $(if ($env:APPDATA) { Join-Path $env:APPDATA 'yazi\config' } else { Join-Path $HOME 'AppData\Roaming\yazi\config' }),
  [string]$Profile = $(if ($env:YAZI_PROFILE) { $env:YAZI_PROFILE } else { 'default' }),
  [ValidateSet('copy', 'link')][string]$Mode = 'copy',
  [switch]$InstallYazi,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$Source = (Resolve-Path $Source).Path

function Invoke-Step([string]$Description, [scriptblock]$Action) {
  if ($DryRun) { Write-Host "dry-run: $Description" } else { & $Action }
}

if ($InstallYazi) {
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    Invoke-Step 'winget install sxyazi.yazi' { winget install --id sxyazi.yazi -e }
  } elseif (Get-Command scoop -ErrorAction SilentlyContinue) {
    Invoke-Step 'scoop install yazi' { scoop install yazi }
  } else {
    Write-Warning 'winget or Scoop is required to install Yazi.'
  }
}

if ((Resolve-Path $Target -ErrorAction SilentlyContinue).Path -eq $Source) {
  Write-Host 'Source and target are the same directory; configuration is already deployed.'
  exit 0
}

Invoke-Step "create $Target" { New-Item -ItemType Directory -Force -Path $Target | Out-Null }
function Deploy-Item([string]$Name) {
  $src = Join-Path $Source $Name
  if (-not (Test-Path $src)) { return }
  $dst = Join-Path $Target (Split-Path $Name -Leaf)
  if ($DryRun) { Write-Host "dry-run: deploy $src -> $dst"; return }
  New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
  if (Test-Path $dst) {
    $backup = "$dst.bak.$(Get-Date -Format yyyyMMddHHmmss)"
    Move-Item -Force $dst $backup
    Write-Host "Backed up $dst to $backup"
  }
  if ($Mode -eq 'link') { New-Item -ItemType SymbolicLink -Path $dst -Target $src | Out-Null }
  else { Copy-Item -Recurse -Force $src $dst }
}

foreach ($item in @('yazi.toml', 'keymap.toml', 'package.toml', 'theme.toml', 'flavors')) { Deploy-Item $item }
$overlay = Join-Path $Source "profiles\$Profile"
if ($Profile -ne 'default' -and -not (Test-Path $overlay)) { throw "Profile not found: $overlay" }
if (Test-Path $overlay) { Get-ChildItem $overlay | ForEach-Object { Deploy-Item $_.FullName.Substring($Source.Length + 1) } }
Write-Host "Yazi configuration deployed to $Target (profile: $Profile, mode: $Mode)"
