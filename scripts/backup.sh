#!/usr/bin/env bash
# Rebuild the dotfiles snapshot from the current system.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${HOME}"
DST="$ROOT/home"

say()  { printf '\033[1;34m[backup]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[backup]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[backup]\033[0m %s\n' "$*" >&2; exit 1; }

[[ "$SRC" == "/" ]] && die "HOME is /; refusing to work."
[[ -d "$SRC/.config" ]] || die "$SRC/.config not found."

say "Source: $SRC"
say "Repo:   $ROOT"

say "Cleaning $DST"
rm -rf -- "$DST"
mkdir -p "$DST/.config" "$DST/.local/bin" "$DST/.local/share/icons" \
         "$DST/.local/state" "$DST/bin" "$DST/Изображения/wall"

copy_dir() {
  local rel="$1"; shift
  if [[ -d "$SRC/$rel" ]]; then
    mkdir -p "$(dirname -- "$DST/$rel")"
    rsync -a "$@" "$SRC/$rel/" "$DST/$rel/"
    say "dir  $rel"
  else
    warn "skip missing dir: $rel"
  fi
}

copy_file() {
  local rel="$1"
  if [[ -f "$SRC/$rel" ]]; then
    mkdir -p "$(dirname -- "$DST/$rel")"
    rsync -a "$SRC/$rel" "$DST/$rel"
    say "file $rel"
  else
    warn "skip missing file: $rel"
  fi
}

# ---- desktop / look -------------------------------------------------------
copy_dir .config/hypr
copy_dir .config/waybar --exclude 'cava.pid' --exclude '__pycache__' --exclude '*.pyc'
copy_dir .config/kitty
copy_dir .config/fish
copy_dir .config/cava
copy_dir .config/btop
copy_dir .config/fastfetch
copy_dir .config/yazi
copy_dir .config/superfile
copy_dir .config/nwg-bar
copy_dir .config/nwg-look
copy_dir .config/wlogout --exclude 'master.zip' --exclude 'widgets-main'
copy_dir .config/wofi-catppuccin --exclude '.git'
copy_dir .config/gtk-3.0
copy_dir .config/gtk-4.0
copy_dir .config/xsettingsd
copy_dir .config/Thunar
copy_dir .config/hypryou

# Neovim: only config, never plugin/mason data.
mkdir -p "$DST/.config/nvim"
for f in init.lua lazy-lock.json; do
  if [[ -f "$SRC/.config/nvim/$f" ]]; then
    cp -a "$SRC/.config/nvim/$f" "$DST/.config/nvim/$f"
    say "file .config/nvim/$f"
  else
    warn "skip missing file: .config/nvim/$f"
  fi
done
if [[ -d "$SRC/.config/nvim/lua" ]]; then
  copy_dir .config/nvim/lua
fi

# ---- individual config files ---------------------------------------------
copy_file .config/user-dirs.dirs
copy_file .config/user-dirs.locale
copy_file .config/QtProject.conf
copy_file .gtkrc-2.0
copy_file .gtkrc-2.0.mine
# nwg-look writes this include target; keep it present even if the live file is missing.
touch "$DST/.gtkrc-2.0.mine"
copy_file .local/state/wallpaper_index

# ---- scripts --------------------------------------------------------------
if [[ -d "$SRC/bin" ]]; then
  rsync -a "$SRC/bin/" "$DST/bin/"
  say "dir  bin"
else
  warn "skip missing dir: bin"
fi
if [[ -d "$SRC/.local/bin" ]]; then
  rsync -a "$SRC/.local/bin/" "$DST/.local/bin/"
  say "dir  .local/bin"
else
  warn "skip missing dir: .local/bin"
fi

# ---- cursor / wallpapers --------------------------------------------------
copy_dir .local/share/icons/Moga-White
copy_dir .local/share/icons/default
if [[ -d "$SRC/Изображения/wall" ]]; then
  rsync -a "$SRC/Изображения/wall/" "$DST/Изображения/wall/"
  say "dir  Изображения/wall"
else
  warn "skip missing dir: Изображения/wall"
fi

# ---- package snapshots ----------------------------------------------------
if command -v pacman >/dev/null 2>&1; then
  mkdir -p "$ROOT/packages"
  LC_ALL=C pacman -Qeq > "$ROOT/packages/pacman-explicit.txt"
  LC_ALL=C pacman -Qqm > "$ROOT/packages/pacman-foreign.txt"
  LC_ALL=C pacman -Qq  > "$ROOT/packages/pacman-all.txt"
  LC_ALL=C pacman -Q   > "$ROOT/packages/versions.txt"
  say "updated package snapshots"
else
  warn "pacman not found; package snapshots left unchanged"
fi

# ---- executable bits ------------------------------------------------------
chmod +x "$DST/bin/"* 2>/dev/null || true
chmod +x "$DST/.local/bin/"* 2>/dev/null || true

# ---- archive --------------------------------------------------------------
mkdir -p "$ROOT/archives"
say "creating archives/configs.tar.gz"
tar -czf "$ROOT/archives/configs.tar.gz" -C "$ROOT" home
( cd "$ROOT" && sha256sum archives/configs.tar.gz > archives/SHA256SUMS )

say "Done."
du -sh "$DST" "$ROOT/archives/configs.tar.gz" 2>/dev/null || true
