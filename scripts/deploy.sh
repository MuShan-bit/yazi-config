#!/usr/bin/env sh
# Deploy this Yazi configuration on macOS, Linux, WSL, or Git Bash.
set -eu

usage() {
  cat <<'EOF'
Usage: deploy.sh [options]

Options:
  --source DIR       Repository directory (default: script's parent)
  --target DIR       Yazi config directory (default: platform config path)
  --profile NAME     Optional overlay under profiles/NAME (default: default)
  --mode MODE        copy or link (default: copy)
  --install-yazi     Install Yazi with the detected package manager
  --dry-run          Print actions without changing files
  -h, --help         Show this help

Examples:
  ./scripts/deploy.sh
  ./scripts/deploy.sh --profile work --mode link
  ./scripts/deploy.sh --target "$HOME/.config/yazi" --dry-run
EOF
}

SOURCE_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TARGET_DIR=""
PROFILE=${YAZI_PROFILE:-default}
MODE=${YAZI_DEPLOY_MODE:-copy}
INSTALL_YAZI=0
DRY_RUN=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --source) SOURCE_DIR=$2; shift 2 ;;
    --target) TARGET_DIR=$2; shift 2 ;;
    --profile) PROFILE=$2; shift 2 ;;
    --mode) MODE=$2; shift 2 ;;
    --install-yazi) INSTALL_YAZI=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$MODE" in
  copy|link) ;;
  *) echo "--mode must be copy or link" >&2; exit 2 ;;
esac

SOURCE_DIR=$(CDPATH= cd -- "$SOURCE_DIR" && pwd)
UNAME=$(uname -s 2>/dev/null || echo unknown)
CONFIG_HOME=${XDG_CONFIG_HOME:-"$HOME/.config"}
case "$UNAME" in
  Darwin|Linux) [ -n "$TARGET_DIR" ] || TARGET_DIR="$CONFIG_HOME/yazi" ;;
  MINGW*|MSYS*|CYGWIN*)
    if [ -z "$TARGET_DIR" ]; then
      if [ -n "${APPDATA:-}" ]; then TARGET_DIR="$APPDATA/yazi/config"; else TARGET_DIR="$HOME/AppData/Roaming/yazi/config"; fi
    fi
    ;;
  *) [ -n "$TARGET_DIR" ] || TARGET_DIR="$CONFIG_HOME/yazi" ;;
esac

log() { printf '%s\n' "$*"; }
run() {
  if [ "$DRY_RUN" -eq 1 ]; then log "dry-run: $*"; else sh -c "$*"; fi
}
quote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\''/g")"; }

install_yazi() {
  [ "$INSTALL_YAZI" -eq 1 ] || return 0
  case "$UNAME" in
    Darwin)
      command -v brew >/dev/null 2>&1 || { echo "Homebrew is required for --install-yazi" >&2; exit 1; }
      run "brew install yazi"
      ;;
    Linux)
      if command -v pacman >/dev/null 2>&1; then run "sudo pacman -S --needed yazi";
      elif command -v apt-get >/dev/null 2>&1; then run "sudo apt-get update && sudo apt-get install -y yazi";
      elif command -v dnf >/dev/null 2>&1; then run "sudo dnf install -y yazi";
      else echo "No supported package manager found; install Yazi manually." >&2; fi
      ;;
    MINGW*|MSYS*|CYGWIN*)
      if command -v winget >/dev/null 2>&1; then run "winget install --id sxyazi.yazi -e";
      elif command -v scoop >/dev/null 2>&1; then run "scoop install yazi";
      else echo "winget or Scoop is required to install Yazi on Windows." >&2; fi
      ;;
    *) echo "Install Yazi manually for this platform." >&2 ;;
  esac
}

copy_item() {
  src=$1; dst=$2
  if [ ! -e "$src" ]; then return 0; fi
  if [ "$DRY_RUN" -eq 1 ]; then log "dry-run: deploy $src -> $dst"; return 0; fi
  mkdir -p "$(dirname -- "$dst")"
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup="$dst.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$backup"
    log "Backed up $dst to $backup"
  fi
  if [ "$MODE" = link ]; then ln -s "$src" "$dst"; else cp -R "$src" "$dst"; fi
}

install_yazi
if [ "$SOURCE_DIR" = "$TARGET_DIR" ]; then
  log "Source and target are the same directory; configuration is already deployed."
  exit 0
fi
run "mkdir -p $(quote "$TARGET_DIR")"
for item in yazi.toml keymap.toml package.toml theme.toml flavors; do
  copy_item "$SOURCE_DIR/$item" "$TARGET_DIR/$item"
done

OVERLAY="$SOURCE_DIR/profiles/$PROFILE"
if [ "$PROFILE" != default ] && [ ! -d "$OVERLAY" ]; then
  echo "Profile not found: $PROFILE (expected $OVERLAY)" >&2
  exit 1
fi
if [ -d "$OVERLAY" ]; then
  for item in "$OVERLAY"/*; do
    [ -e "$item" ] || continue
    copy_item "$item" "$TARGET_DIR/$(basename -- "$item")"
  done
fi

log "Yazi configuration deployed to $TARGET_DIR (profile: $PROFILE, mode: $MODE)"
