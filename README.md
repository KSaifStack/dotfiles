<div align="center">

# Dotfiles

<img width="480" height="270" alt="OfficalLarpp-fixed(1)" src="https://github.com/user-attachments/assets/6d0648b6-c258-48fe-bc3e-0afc063c6ca2" />

</div>

---

Personal Hyprland setup on Fedora. Everything the running desktop needs is in
this repo; `install.sh` links it into `$HOME` on a new machine.

Currently running **Fedora 45** with **Hyprland 0.57.2**.

## Components

| Category | Component | Core Tools & Packages |
| :--- | :--- | :--- |
| **Window Manager** | Hyprland | `hyprland` `xorg-x11-server-Xwayland` |
| **Status Bar** | Waybar | scripts/status monitors, cava, night mode |
| **Terminal Emulator**| Kitty | Tokyo Night |
| **Application Menu** | Rofi | Custom Wayland dmenu execution layers |
| **Notifications** | Mako | Tokyo Night styled popups |
| **Lock / Idle** | Hyprlock / Hypridle | lock, dpms and suspend timing in `hypridle.conf` |
| **Media & Volume** | SwayOSD | `swayosd-server` & `swayosd-client` volume/backlight overlays |
| **Screen Capture** | Grimblast | Area and active window clipboard capture layers |
| **Night Light** | Hyprsunset | Blue-light filtration layer (`-t 4000`) |
| **Wallpaper Engine** | SWWW / Script | Handled via custom initialization script routines |
| **Monitors** | nwg-displays | Layout editor, writes `nwg-displays/hyprland-monitors.conf` |

## Install

```bash
git clone git@github.com:KSaifStack/dotfiles.git
cd dotfiles
./install.sh
```

The script detects the current session, links the config directories into
`~/.config`, installs helper scripts into `~/.local/bin`, pulls the packages the
keybindings assume, and installs the Flatpak apps. Existing directories are
moved to `*.bak` rather than deleted.

## Layout

| Path | Linked to | Contents |
| :--- | :--- | :--- |
| `hypr/` | `~/.config/hypr` | `hyprland.lua`, `hyprland.conf`, `hyprlock.conf`, `hypridle.conf`, `monitors.conf`, `scripts/` |
| `waybar/` | `~/.config/waybar` | `config`, `style.css`, `scripts/`, `nightmode_menu.xml` |
| `kitty/` | `~/.config/kitty` | `kitty.conf` |
| `rofi/` | `~/.config/rofi` | `config.rasi`, `dropdown.rasi`, `scripts/` |
| `mako/` | `~/.config/mako` | `config` |
| `nwg-displays/` | `~/.config/nwg-displays` | monitor layout + editor settings |
| `cava/` | copied to `~/.config/cava` | `config-waybar` used by the Waybar cava module |
| `gtk-3.0/`, `gtk-4.0/` | `~/.config/...` | themes and `settings.ini` (dark defaults) |
| `bin/` | installed to `~/.local/bin` | `cliphist-rofi-img`, `rofi-bluetooth` |
| `fastfetch/` | `~/.config/fastfetch` | shell banner |
| `wallpapers/` | `~/.local/share/wallpapers` | `content.png` |
| `.bashrc` | `~/.bashrc` | shell profile |

## Hyprland 0.57: two config formats

Hyprland dropped `hyprlang` (`.conf`) configs in 0.57 in favour of Lua, so both
files are kept side by side in `hypr/`:

- `hyprland.lua` — read by Hyprland 0.55+ and the only format 0.57+ understands.
- `hyprland.conf` — the original config, still read by anything older than 0.57.

Whichever Hyprland version is installed picks up its own file, so the same
checkout works on both.

## Upgrading Fedora

Notes from the 43 → 45 upgrade, since it is not a plain `dnf` upgrade:

1. **The Hyprland COPR moved.** `solopasha/hyprland` (what this repo used
   through Fedora 43) is abandoned and no longer serves packages.
   `sdegler/hyprland` is the maintained one; it has no `fedora-43` chroot, so
   `dnf copr enable` fails there — `install.sh` writes the repo file directly
   using `$releasever`.
2. **Two conflicts must be cleared first:** the `gpgme2`/`qgpgme2`/`gpgme2pp`
   stack (replaced by `gpgme` in F45) and the renamed Node.js stack
   (`nodejs-libs` conflicts with `nodejs22-libs` on `libnode.so.127`). Removing
   `gpgme2pp qgpgme2-qt6 gpgme2 nodejs nodejs-libs nodejs-docs nodejs-full-i18n`
   resolves both.
3. Then stage the upgrade:

   ```bash
   sudo dnf system-upgrade download -y --releasever=45 --allowerasing
   sudo dnf system-upgrade reboot
   ```

   The transaction (about 6 GiB) is staged in `/usr/lib/sysimage/libdnf5/offline`
   and runs offline during the reboot.
4. **After the upgrade, Hyprland 0.57 ignores `hyprland.conf` entirely** — the
   Lua config is what loads. Verify it before rebooting:

   ```bash
   luac -p ~/.config/hypr/hyprland.lua
   ```

   If Hyprland starts with a bare desktop, it is reading neither file: check
   `~/.config/hypr` still points at this repo and that `hyprland.lua` exists.
