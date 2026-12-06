#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Colors ────────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()     { echo -e "${GREEN}→${NC} $1"; }
warn()    { echo -e "${YELLOW}⚠${NC}  $1"; }
success() { echo -e "${GREEN}✓${NC} $1"; }
info()    { echo -e "${BLUE}i${NC}  $1"; }

# ── Menu Helper Function ──────────────────────────────────────────────────────
ask_yes_no() {
    while true; do
        read -p "   $1 [y/n]: " yn
        case $yn in
            [Yy]* ) return 0;;
            [Nn]* ) return 1;;
            * ) echo "Please answer yes (y) or no (n).";;
        esac
    done
}

# ── Check Fedora ──────────────────────────────────────────────────────────────
if ! grep -q "Fedora" /etc/os-release 2>/dev/null; then
  warn "This script is designed for Fedora. Proceed with caution."
fi

# ── Detect Active Terminal Environment ────────────────────────────────────────
DETECTED_TERM="Unknown Terminal"
IS_KITTY=0

if [ -n "$KITTY_PID" ]; then
    DETECTED_TERM="Kitty"
    IS_KITTY=1
elif [ "$TERM_PROGRAM" = "Ghostty" ]; then
    DETECTED_TERM="Ghostty"
elif [ "$TERM_PROGRAM" = "WezTerm" ]; then
    DETECTED_TERM="WezTerm"
elif [ "$TERM_PROGRAM" = "Alacritty" ] || [ "$ALACRITTY_LOG" ]; then
    DETECTED_TERM="Alacritty"
else
    # Fallback to checking the parent process name
    PARENT_PROC=$(ps -p $PPID -o comm= 2>/dev/null | tr -d ' ')
    if [ -n "$PARENT_PROC" ]; then
        DETECTED_TERM="$PARENT_PROC"
        if [[ "$PARENT_PROC" == *"kitty"* ]]; then
            IS_KITTY=1
        fi
    fi
fi

# ── Core Component Evaluation ─────────────────────────────────────────────────
HYPR_INSTALLED=0
if command -v hyprland &> /dev/null; then
    HYPR_INSTALLED=1
fi

# Configuration flow flags
INSTALL_CORE_CONFIGS=1
INSTALL_KITTY_CONFIG=1
INSTALL_DEPS=1
INSTALL_FLATPAKS=1

echo "=========================================================="
info "System Profile Check Complete"
info "Detected Terminal Session: ${GREEN}$DETECTED_TERM${NC}"
if [ $HYPR_INSTALLED -eq 1 ]; then
    info "Hyprland Status: ${GREEN}Detected${NC}"
else
    info "Hyprland Status: ${YELLOW}Not Found${NC}"
fi
echo "=========================================================="
echo ""

if [ $HYPR_INSTALLED -eq 1 ]; then
    echo "Choose what components you want to refresh or configure:"
    echo "--------------------------------------------------------"
    
    if ask_yes_no "Update and sync core configurations? (Waybar, Hypr, GTK)"; then
        INSTALL_CORE_CONFIGS=1
    else
        INSTALL_CORE_CONFIGS=0
    fi
    
    # Conditional custom prompt based directly on terminal detection!
    if [ $IS_KITTY -eq 1 ]; then
        if ask_yes_no "I noticed you are currently using Kitty. Overwrite Kitty profiles with your Tokyo Night configs?"; then
            INSTALL_KITTY_CONFIG=1
        else
            INSTALL_KITTY_CONFIG=0
        fi
    else
        if ask_yes_no "Apply Kitty environment configurations anyway for future use?"; then
            INSTALL_KITTY_CONFIG=1
        else
            INSTALL_KITTY_CONFIG=0
        fi
    fi
    
    if ask_yes_no "Install/Verify native DNF system dependencies? (SwayOSD, fastfetch, tools)"; then
        INSTALL_DEPS=1
    else
        INSTALL_DEPS=0
    fi
    
    if ask_yes_no "Install/Verify Flatpak client applications? (Zen Browser, Equicord)"; then
        INSTALL_FLATPAKS=1
    else
        INSTALL_FLATPAKS=0
    fi
    echo ""
else
    log "Initiating absolute fresh system deployment..."
fi

# ── Symlink Config Directories ────────────────────────────────────────────────
log "Processing configuration linking stage..."

link() {
  local src="$DOTFILES_DIR/$1"
  local dst="$HOME/.config/$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] || [ -e "$dst" ]; then
    if [ ! -L "$dst" ] && [ -d "$dst" ]; then
      mv "$dst" "$dst.bak"
      warn "Backed up existing physical directory $dst → $dst.bak"
    else
      rm -rf "$dst"
    fi
  fi
  ln -sf "$src" "$dst"
  echo "  linked ~/.config/$2"
}

if [ $INSTALL_CORE_CONFIGS -eq 1 ]; then
    link "hypr"         "hypr"
    link "waybar"       "waybar"
    link "mako"         "mako"
    link "rofi"         "rofi"
    link "nwg-displays" "nwg-displays"
    link "fastfetch"    "fastfetch"
    link "gtk-3.0"      "gtk-3.0"
    link "gtk-4.0"      "gtk-4.0"

    log "Linking .bashrc profile..."
    if [ -L "$HOME/.bashrc" ] || [ -f "$HOME/.bashrc" ]; then
      if [ ! -L "$HOME/.bashrc" ]; then
        mv "$HOME/.bashrc" "$HOME/.bashrc.bak"
        warn "Backed up existing profile .bashrc → .bashrc.bak"
      else
        rm -f "$HOME/.bashrc"
      fi
    fi
    ln -sf "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
    
    log "Deploying wallpaper system assets..."
    mkdir -p "$HOME/.local/share/wallpapers"
    if [ -f "$DOTFILES_DIR/wallpapers/content.png" ]; then
      cp "$DOTFILES_DIR/wallpapers/content.png" "$HOME/.local/share/wallpapers/"
    fi
    if [ -f "$DOTFILES_DIR/hypr/set-wallpaper.sh" ]; then
      chmod +x "$DOTFILES_DIR/hypr/set-wallpaper.sh"
    fi

    log "Installing helper scripts into ~/.local/bin..."
    mkdir -p "$HOME/.local/bin"
    for helper in "$DOTFILES_DIR"/bin/*; do
      [ -f "$helper" ] || continue
      install -m 755 "$helper" "$HOME/.local/bin/$(basename "$helper")"
      echo "  installed ~/.local/bin/$(basename "$helper")"
    done

    log "Installing waybar's cava profile..."
    mkdir -p "$HOME/.config/cava"
    if [ -f "$DOTFILES_DIR/cava/config-waybar" ]; then
      install -m 644 "$DOTFILES_DIR/cava/config-waybar" "$HOME/.config/cava/config-waybar"
    fi
else
    info "Skipping core structural configurations."
fi

if [ $INSTALL_KITTY_CONFIG -eq 1 ]; then
    link "kitty" "kitty"
else
    info "Skipping Kitty terminal customization profile."
fi

# ── Core Core Packages Download (Only on absolute fresh installs) ────────────
if [ $HYPR_INSTALLED -eq 0 ]; then
    log "Direct fetching core display stack components via DNF channels..."
    sudo dnf install -y hyprland xorg-x11-server-Xwayland
fi

# ── Native Dependencies Installation ──────────────────────────────────────────
if [ $INSTALL_DEPS -eq 1 ]; then
    log "Setting up external package keys & dependencies..."
    if [ ! -f /etc/yum.repos.d/vscode.repo ]; then
      sudo sh -c 'echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" > /etc/yum.repos.d/vscode.repo'
    fi
    # Hyprland is not in Fedora's own repositories. This setup used the
    # solopasha/hyprland COPR through Fedora 43, but that COPR is abandoned;
    # sdegler/hyprland is the maintained one and ships the current releases.
    # The repo file is written by hand because `dnf copr enable` refuses Fedora
    # chroots the COPR has not published for yet (it has no fedora-43 chroot).
    HYPR_COPR_FILE="/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:sdegler:hyprland.repo"
    if [ ! -f "$HYPR_COPR_FILE" ]; then
      sudo sh -c 'cat > "'"$HYPR_COPR_FILE"'" <<EOF
[copr:copr.fedorainfracloud.org:sdegler:hyprland]
name=Copr repo for hyprland owned by sdegler
baseurl=https://download.copr.fedorainfracloud.org/results/sdegler/hyprland/fedora-\$releasever-\$basearch/
type=rpm-md
skip_if_unavailable=True
gpgcheck=1
gpgkey=https://download.copr.fedorainfracloud.org/results/sdegler/hyprland/pubkey.gpg
repo_gpgcheck=0
enabled=1
enabled_metadata=1
EOF'
    fi

    sudo dnf copr enable -y erikreider/grimblast || warn "grimblast COPR unavailable, install it from Flathub instead."

    log "Installing packages required by your environment bindings..."
    sudo dnf install -y \
      waybar hypridle hyprlock hyprpaper swww hyprsunset swayosd swayosd-libinput \
      grimblast xdg-desktop-portal-hyprland xdg-desktop-portal-gtk kitty neovim \
      kvantum qt5-qtstyleplugins sassc cmake extra-cmake-modules powertop fastfetch \
      brightnessctl playerctl grim slurp wl-clipboard cliphist network-manager-applet \
      blueman pavucontrol polkit-kde nwg-look python3 rofi-wayland pulseaudio-utils flatpak code \
      mako gawk wf-recorder gnome-keyring

    # nwg-displays (used to generate the monitor layout) is not packaged for Fedora.
    command -v nwg-displays > /dev/null || warn "nwg-displays is not in Fedora repos: install it with 'pip install --user nwg-displays'."

    if ! sudo dnf install -y ollama 2>/dev/null; then
      warn "Ollama not in native channel pools. Pulling via official runtime link..."
      curl -fsSL https://ollama.com/install.sh | sh || warn "External engine pull failed."
    fi
    
    sudo systemctl enable --now swayosd-libinput-backend.service || warn "Could not start swayosd service."
else
    info "Skipping package dependencies stage."
fi

# ── Flatpak Applications Delivery ─────────────────────────────────────────────
if [ $INSTALL_FLATPAKS -eq 1 ]; then
    log "Verifying and updating Flatpak system software..."
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub app.zen_browser.zen
    flatpak install -y flathub org.equicord.equibop
else
    info "Skipping application download stage."
fi

# ── System Permissions and Final Initialization ──────────────────────────────
log "Enforcing permissions across local scripts..."
find "$DOTFILES_DIR/hypr/scripts" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
find "$DOTFILES_DIR/waybar/scripts" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
find "$DOTFILES_DIR/rofi/scripts" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true

BASHRC="$DOTFILES_DIR/.bashrc"
if ! grep -q "^fastfetch" "$BASHRC" 2>/dev/null; then
  echo -e "\n# System monitoring banner\nfastfetch" >> "$BASHRC"
fi

systemctl --user enable --now hypridle || warn "Could not enable hypridle process manager."

if [ $INSTALL_CORE_CONFIGS -eq 1 ] && [ -f "$HOME/.config/hypr/set-wallpaper.sh" ]; then
  log "Refreshing background display server session..."
  bash "$HOME/.config/hypr/set-wallpaper.sh" || warn "Live display target execution deferred until next active shell session."
fi

echo ""
success "Wizard completed successfully!"
echo ""