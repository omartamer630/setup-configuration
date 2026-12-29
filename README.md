# Setup Configuration

Reproducible, one-shot provisioning scripts and desktop configurations to bootstrap a Linux workstation — from a bare OS to a complete **Hyprland + Noctalia + SDDM** Wayland desktop alongside **Docker**, **Kubernetes (Kind)**, **Terraform / AWS CLI**, and **Zsh**.

---

## Modules Overview

| Module | Purpose | Target Platforms |
| :--- | :--- | :--- |
| [`hyprlandconfigs/`](hyprlandconfigs/) | Full Wayland desktop: **Hyprland**, **Noctalia**, **Kitty**, fonts, and custom Qt 6 **SDDM** (`hyprland-macos`) theme | Fedora Linux |
| [`docker/`](docker/) | Install Docker Engine, CLI, Containerd, Buildx, and Compose plugin | Debian/Ubuntu, RHEL/Fedora, Arch, openSUSE, Alpine |
| [`k8s/`](k8s/) | Install `kubectl` + `kind`, provision a multi-node Kind cluster with `ingress-nginx` | Debian/Ubuntu, RHEL/Fedora, Arch, openSUSE, Alpine |
| [`terraform/`](terraform/) | Install AWS CLI v2 and HashiCorp Terraform | Debian/Ubuntu, RHEL/Fedora, Arch, openSUSE, Alpine |
| [`machine-setup/`](machine-setup/) | Bootstrap Zsh, Oh My Zsh, plugins, `autojump`, and `jovial` theme | Debian/Ubuntu, RHEL/Fedora, Arch, openSUSE, Alpine, WSL |
| [`lib/`](lib/) | Shared cross-distro package manager helpers ([`pkg.sh`](lib/pkg.sh)) | Internal |

---

## Quick Start

```bash
git clone https://github.com/omartamer630/setup-configuration.git
cd setup-configuration
```

---

## 1. Hyprland + Noctalia + SDDM Desktop (`hyprlandconfigs/`)

Complete Fedora Wayland desktop environment with a custom macOS-inspired dark glassmorphic **SDDM** login screen (`hyprland-macos`) built in **Qt 6 QML**.

### What It Includes
- **Compositor & Shell**: `hyprland`, `hyprpolkitagent`, `hyprshot`, `hyprland-guiutils`, `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk`, `noctalia`, `noctalia-hyprland-meta`
- **Terminal & Clipboard**: `kitty` (JetBrains Mono, frosted transparency, slanted powerline tabs, Noctalia colors), `wl-clip-persist`
- **File Manager & Qt Dark Mode**: `dolphin`, `qt6ct`, `qt5ct`, `breeze-icon-theme`, `kf6-breeze-icons` (synced to Noctalia's dark palette via `QT_QPA_PLATFORMTHEME=qt6ct`)
- **Typography**: `adwaita-sans-fonts`, `jetbrains-mono-fonts`, `google-noto-sans-fonts`
- **Display Manager & Theme**: `sddm` + `sddm-wayland-generic` + custom [`hyprland-macos`](hyprlandconfigs/sddm/hyprland-macos/) theme (`qt6-qt5compat`, `qt6-qtdeclarative`)
- **Dotfiles**: [`configs/hypr/`](hyprlandconfigs/configs/hypr/), [`configs/noctalia/`](hyprlandconfigs/configs/noctalia/), [`configs/kitty/`](hyprlandconfigs/configs/kitty/), [`configs/qt6ct/`](hyprlandconfigs/configs/qt6ct/), [`configs/qt5ct/`](hyprlandconfigs/configs/qt5ct/), [`configs/environment.d/`](hyprlandconfigs/configs/environment.d/)

### Full Desktop Installation (Fresh Fedora)

```bash
./hyprlandconfigs/install.sh
```

This script:
1. Enables the `lionheartp/Hyprland` and `leloubil/wl-clip-persist` COPR repositories.
2. Installs all Hyprland, Noctalia, Kitty, Dolphin, Qt theming, icon, font, and SDDM packages.
3. Backs up existing user configs and deploys the repository configs via [`apply-configs.sh`](hyprlandconfigs/apply-configs.sh).
4. Installs the `hyprland-macos` theme to `/usr/share/sddm/themes/hyprland-macos/` and drop-in config to `/etc/sddm.conf.d/10-hyprland-macos.conf`.
5. Sets `graphical.target` as default, switches `display-manager.service` to `sddm.service` (keeping `gdm` / `greetd` installed), and pre-seeds `hyprland.desktop` as the default session.

### Apply User Configs Only (Existing Hyprland Setup)

```bash
# Deploy Hyprland, Noctalia, Kitty, and Qt/Dolphin dark-mode configs with backup & live reload
./hyprlandconfigs/apply-configs.sh

# Same as above, plus install Kitty/Dolphin/qt6ct/icons/fonts via dnf first
./hyprlandconfigs/apply-configs.sh --with-packages
```

### SDDM Theme Only (Install, Preview, Switch)

```bash
# Back up current DM configs, install SDDM + theme (without switching DM yet)
sudo ./hyprlandconfigs/sddm/install-sddm.sh

# Preview theme safely inside your current Wayland session
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/hyprland-macos

# Switch display-manager.service to SDDM
sudo ./hyprlandconfigs/sddm/install-sddm.sh --switch
```

### Display Manager Rollback (from TTY `Ctrl + Alt + F3`)

```bash
sudo ./hyprlandconfigs/sddm/rollback-dm.sh greetd   # Restore greetd
# or
sudo ./hyprlandconfigs/sddm/rollback-dm.sh gdm      # Switch to GDM
```

See [`hyprlandconfigs/README.md`](hyprlandconfigs/README.md) for full details.

---

## 2. Docker (`docker/`)

Auto-detects your distribution and installs Docker Engine, CLI, Containerd, Buildx, and Docker Compose from Docker's official repositories.

```bash
sudo bash docker/setup.sh
```

> Log out and back in (or run `newgrp docker`) after installation to use Docker without `sudo`.

---

## 3. Kubernetes with Kind (`k8s/`)

Installs `kubectl` and `kind`, provisions a local Kind cluster (control-plane node with ports `80`/`443` forwarded + worker node), deploys `ingress-nginx`, and applies a sample Ingress.

```bash
sudo ./k8s/setup.sh
```

**Prerequisite:** Docker must be installed and running.

- [`k8s/kind-config.yml`](k8s/kind-config.yml) — Cluster topology definition
- [`k8s/ingress.yml`](k8s/ingress.yml) — Sample Ingress route (update `service.name` to match your service)

---

## 4. Terraform & AWS CLI (`terraform/`)

Installs AWS CLI v2 and HashiCorp Terraform using native repositories or checksum-verified official binaries.

```bash
./terraform/aws-terraform-setup.sh
```

---

## 5. Shell Environment (`machine-setup/`)

Bootstraps Zsh with Oh My Zsh, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-history-enquirer`, `autojump`, the `jovial` theme, and a pre-configured [`.zshrc`](machine-setup/.zshrc):

```bash
bash machine-setup/setup.sh
```

---

## Troubleshooting

- **`permission denied ... docker.sock`**: Re-run `sudo ./docker/setup.sh`, then log out/in or run `newgrp docker`.
- **Network timeouts during downloads**: Scripts use short timeouts, retries, and GitHub release mirrors. If behind a proxy, export proxy variables and run with `sudo -E`. You can also override `KIND_URL=<mirror>`.
- **Skip system package upgrade**: Prefix commands with `SKIP_UPDATE=1 ./script.sh`.
- **`kubectl` cannot connect to cluster**: `kubeconfig` is written to the invoking user's `~/.kube/config` even when run under `sudo`.
- **SDDM fails to start or black screen**: Switch to TTY3 (`Ctrl + Alt + F3`), run `sudo ./hyprlandconfigs/sddm/rollback-dm.sh greetd` (or `gdm`), and inspect `journalctl -u sddm -b`.

---

## Requirements

- Linux distribution (Fedora, Ubuntu, Debian, RHEL/Rocky/AlmaLinux, Arch, openSUSE, Alpine, or WSL)
- Active internet connection
- `curl` and `git`

---

## License

MIT
