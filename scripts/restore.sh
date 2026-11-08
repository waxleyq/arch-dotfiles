#!/usr/bin/env bash
# Restore the Arch + Hyprland desktop from this repository.
# Run as a normal user with sudo, not as root.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
NO_DM=0
SKIP_AUR=0
SKIP_NVIM=0
WITH_OPTIONAL=0
BACKUP=1

say()  { printf '\033[1;34m[restore]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[restore]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[restore]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Usage: bash scripts/restore.sh [options]

Options:
  --no-dm               Do not enable GDM (start Hyprland from a TTY)
  --skip-aur            Do not install AUR packages (look will be incomplete)
  --skip-nvim           Do not preinstall Neovim plugins / Mason packages
  --with-optional-apps  Also install optional-official.txt and optional-aur.txt
  --no-backup           Do not back up existing ~/.config etc.
  -h, --help            Show this help
EOF
}

while (($#)); do
  case "$1" in
    --no-dm)              NO_DM=1 ;;
    --skip-aur)           SKIP_AUR=1 ;;
    --skip-nvim)          SKIP_NVIM=1 ;;
    --with-optional-apps) WITH_OPTIONAL=1 ;;
    --no-backup)          BACKUP=0 ;;
    -h|--help)            usage; exit 0 ;;
    *) die "Unknown option: $1 (try --help)" ;;
  esac
  shift
done

[[ $EUID -ne 0 ]] || die "Run this as a normal user, not root."
[[ -f /etc/arch-release ]] || die "This script is for Arch Linux."
command -v pacman >/dev/null || die "pacman not found."
command -v sudo   >/dev/null || die "sudo not found."
[[ -d "$ROOT/home" ]] || die "home/ not found next to scripts/."
[[ -f "$ROOT/packages/appearance.txt" ]] || die "packages/appearance.txt not found."

say "Repo: $ROOT"
say "Target HOME: $HOME"

sudo -v

install_official_list() {
  local file="$1"
  [[ -f "$file" ]] || { warn "missing list: $file"; return 0; }
  local -a pkgs=()
  mapfile -t pkgs < <(grep -vE '^[[:space:]]*(#|$)' "$file")
  ((${#pkgs[@]})) || return 0
  say "Installing official packages from ${file#$ROOT/}"
  sudo pacman -S --needed --noconfirm "${pkgs[@]}"
}

install_aur_list() {
  local file="$1"
  [[ -f "$file" ]] || { warn "missing list: $file"; return 0; }
  local -a pkgs=()
  mapfile -t pkgs < <(grep -vE '^[[:space:]]*(#|$)' "$file")
  ((${#pkgs[@]})) || return 0
  say "Installing AUR packages from ${file#$ROOT/}"
  yay -S --needed --noconfirm "${pkgs[@]}"
}

# ---------------------------------------------------------------------------
# 1. Base system + official packages
# ---------------------------------------------------------------------------
say "Updating the system..."
sudo pacman -Syu --noconfirm
sudo pacman -S --needed --noconfirm base-devel git curl

install_official_list "$ROOT/packages/appearance.txt"

if (( WITH_OPTIONAL )); then
  install_official_list "$ROOT/packages/optional-official.txt"
fi

# ---------------------------------------------------------------------------
# 2. AUR helper + AUR packages
# ---------------------------------------------------------------------------
if (( SKIP_AUR )); then
  warn "Skipping AUR packages (--skip-aur). Graphite theme, wlogout and some fonts will be missing."
else
  if ! command -v yay >/dev/null 2>&1; then
    say "Building yay from AUR..."
    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
    ( cd "$tmpdir/yay" && makepkg -si --noconfirm )
    rm -rf "$tmpdir"
    trap - EXIT
  fi

  install_aur_list "$ROOT/packages/aur.txt"

  if (( WITH_OPTIONAL )); then
    install_aur_list "$ROOT/packages/optional-aur.txt"
  fi
fi

# ---------------------------------------------------------------------------
# 3. Back up conflicting files, then copy the dotfiles
# ---------------------------------------------------------------------------
if (( BACKUP )); then
  backup_dir="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
  say "Backing up existing config files to $backup_dir"
  mkdir -p "$backup_dir"
  for rel in \
    .config \
    .gtkrc-2.0 \
    .local/bin \
    .local/state/wallpaper_index \
    .local/share/icons/Moga-White \
    bin \
    "Изображения/wall"
  do
    if [[ -e "$HOME/$rel" || -L "$HOME/$rel" ]]; then
      mkdir -p "$backup_dir/$(dirname -- "$rel")"
      cp -a "$HOME/$rel" "$backup_dir/$rel"
    fi
  done
fi

say "Copying home/ into $HOME"
cp -a "$ROOT/home/." "$HOME/"
chmod +x "$HOME/bin/"* 2>/dev/null || true
chmod +x "$HOME/.local/bin/"* 2>/dev/null || true

# ---------------------------------------------------------------------------
# 4. Replace hardcoded /home/waxley with the real $HOME in text files
# ---------------------------------------------------------------------------
say "Rewriting /home/waxley paths to $HOME where needed"
escaped_home="${HOME//&/\\&}"
search_paths=()
for p in "$HOME/.config" "$HOME/bin" "$HOME/.local/bin" "$HOME/.local/state" \
         "$HOME/.gtkrc-2.0" "$HOME/.gtkrc-2.0.mine"; do
  [[ -e "$p" ]] && search_paths+=("$p")
done
if ((${#search_paths[@]})); then
  while IFS= read -r -d '' f; do
    sed -i "s|/home/waxley|$escaped_home|g" "$f"
  done < <(grep -rlIZ --binary-files=without-match -F '/home/waxley' "${search_paths[@]}" 2>/dev/null || true)
fi

# ---------------------------------------------------------------------------
# 5. Make Hyprland apply the wallpaper on startup
# ---------------------------------------------------------------------------
if [[ -f "$HOME/.config/hypr/hyprland.lua" ]]; then
  say "Adding wallpaper autostart to hyprland.lua"
  python3 - "$HOME/.config/hypr/hyprland.lua" <<'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text(encoding="utf-8")
if 'hl.exec_cmd("sleep 1; awww img' in text:
    raise SystemExit(0)

needle = '\n    hl.exec_cmd("awww-daemon")'
line = '    hl.exec_cmd("sleep 1; awww img \\"$HOME/Изображения/wall/11.jpg\\"")'
if needle in text:
    text = text.replace(needle, needle + "\n" + line, 1)
    path.write_text(text, encoding="utf-8")
else:
    print("warning: awww-daemon autostart line not found; wallpaper autostart not added", file=sys.stderr)
PY
fi

# ---------------------------------------------------------------------------
# 6. Wallpaper symlink and state
# ---------------------------------------------------------------------------
mkdir -p "$HOME/Изображения/wall" "$HOME/.cache" "$HOME/.local/state"
wall="$HOME/Изображения/wall/11.jpg"
if [[ ! -f "$wall" ]]; then
  wall="$(find "$HOME/Изображения/wall" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
    | LC_ALL=C sort | head -n1 || true)"
fi
if [[ -n "${wall:-}" && -f "$wall" ]]; then
  ln -sfn "$wall" "$HOME/.cache/current_wallpaper"
  printf '%s\n' "$wall" > "$HOME/.local/state/wallpaper_index"
  say "Wallpaper: $wall"
else
  warn "No wallpaper image found in ~/Изображения/wall; add one and run ~/bin/wallpaper-next"
fi

# ---------------------------------------------------------------------------
# 7. Fish, locale, keyboard
# ---------------------------------------------------------------------------
if ! grep -qxF '/usr/bin/fish' /etc/shells 2>/dev/null; then
  echo '/usr/bin/fish' | sudo tee -a /etc/shells >/dev/null
fi
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "/usr/bin/fish" ]]; then
  say "Setting fish as login shell for $USER"
  sudo chsh -s /usr/bin/fish "$USER"
fi

say "Configuring locale and keyboard"
sudo sed -i 's/^#[[:space:]]*ru_RU\.UTF-8 UTF-8/ru_RU.UTF-8 UTF-8/' /etc/locale.gen
if ! grep -qE '^ru_RU\.UTF-8 UTF-8' /etc/locale.gen; then
  echo 'ru_RU.UTF-8 UTF-8' | sudo tee -a /etc/locale.gen >/dev/null
fi
sudo locale-gen
sudo localectl set-locale LANG=ru_RU.UTF-8
sudo localectl set-keymap ru

sudo mkdir -p /etc/X11/xorg.conf.d
sudo tee /etc/X11/xorg.conf.d/00-keyboard.conf >/dev/null <<'EOF'
Section "InputClass"
        Identifier "system-keyboard"
        MatchIsKeyboard "on"
        Option "XkbLayout" "us,ru"
        Option "XkbVariant" ","
        Option "XkbOptions" "grp:alt_shift_toggle"
EndSection
EOF

# ---------------------------------------------------------------------------
# 8. XDG user directories
# ---------------------------------------------------------------------------
if command -v xdg-user-dirs-update >/dev/null 2>&1; then
  xdg-user-dirs-update --force || true
fi

# ---------------------------------------------------------------------------
# 9. Services / display manager
# ---------------------------------------------------------------------------
sudo systemctl enable NetworkManager.service 2>/dev/null || true
sudo systemctl enable bluetooth.service 2>/dev/null || true

say "Enabling PipeWire user services"
systemctl --user enable --now pipewire.service pipewire-pulse.service wireplumber.service 2>/dev/null || \
  sudo systemctl --global enable pipewire.service pipewire-pulse.service wireplumber.service 2>/dev/null || \
  warn "Could not enable PipeWire user services automatically; enable them after login with systemctl --user."

if (( NO_DM == 0 )); then
  if [[ -f /usr/lib/systemd/system/gdm.service ]]; then
    say "Enabling GDM"
    sudo systemctl enable gdm.service
    sudo systemctl set-default graphical.target
  else
    warn "gdm.service not found; install gdm or use --no-dm"
  fi
fi

# ---------------------------------------------------------------------------
# 10. Neovim plugins (optional pre-warm)
# ---------------------------------------------------------------------------
if (( SKIP_NVIM == 0 )); then
  if command -v nvim >/dev/null 2>&1; then
    say "Preinstalling Neovim plugins from lazy-lock.json (may take a while)"
    if ! nvim --headless "+Lazy! sync" +qa; then
      warn "Lazy sync failed; run :Lazy sync manually after first start."
    fi
    if ! nvim --headless "+MasonInstall pyright debugpy" +qa; then
      warn "Mason install failed; run :MasonInstall pyright debugpy manually."
    fi
  fi
fi

# ---------------------------------------------------------------------------
# 11. Final checks and instructions
# ---------------------------------------------------------------------------
if [[ ! -f /usr/share/wayland-sessions/hyprland.desktop ]]; then
  warn "hyprland.desktop not found in /usr/share/wayland-sessions."
  warn "You can still start Hyprland from a TTY with: Hyprland"
fi

if (( NO_DM == 1 )); then
  login_step="  2. Log in on a TTY and start Hyprland: Hyprland   (or: start-hyprland)"
else
  login_step="  2. In GDM choose the Hyprland session and log in."
fi

if (( BACKUP == 1 )); then
  backup_note="  - Your old configs, if any, are in ${backup_dir:-~/.dotfiles-backup-*}."
else
  backup_note="  - Existing configs were not backed up (--no-backup)."
fi

cat <<EOF

$(printf '\033[1;32m[restore] Done.\033[0m')

Next steps:
  1. sudo reboot
$login_step
  3. Wallpaper should appear automatically; if not, press SUPER+W
     or run: ~/bin/wallpaper-next
  4. If your monitor is not DVI-D-1, edit the monitor name in
     ~/.config/hypr/hyprlock.conf (see README.md).
  5. If Neovim plugins were skipped or failed:
       nvim
       :Lazy sync
       :MasonInstall pyright debugpy

Notes:
  - Audio uses PipeWire (pipewire-pulse), not PulseAudio.
  - NVIDIA drivers are NOT installed automatically; see packages/hardware-optional.txt.
$backup_note
EOF
