#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_USER="${SUDO_USER:-$USER}"

echo "==> [1/6] Enabling required Fedora COPR repositories"
sudo dnf install -y dnf-plugins-core
sudo dnf copr enable -y lionheartp/Hyprland
sudo dnf copr enable -y leloubil/wl-clip-persist

echo "==> [2/6] Installing Hyprland, Noctalia, Kitty, Dolphin, Qt theming, fonts, and SDDM packages"
sudo dnf install -y \
    hyprland \
    hyprpolkitagent \
    hyprshot \
    hyprland-guiutils \
    xdg-desktop-portal-hyprland \
    xdg-desktop-portal-gtk \
    noctalia \
    noctalia-hyprland-meta \
    kitty \
    dolphin \
    qt6ct \
    qt5ct \
    breeze-icon-theme \
    kf6-breeze-icons \
    wl-clip-persist \
    adwaita-sans-fonts \
    jetbrains-mono-fonts \
    google-noto-sans-fonts \
    sddm \
    sddm-wayland-generic \
    qt6-qt5compat \
    qt6-qtdeclarative

echo "==> [3/6] Deploying user configs (Hyprland, Noctalia, Kitty, Qt6ct/Qt5ct, environment.d)"
"${SCRIPT_DIR}/apply-configs.sh"

echo "==> [4/6] Installing SDDM hyprland-macos theme and enabling SDDM as default DM"
sudo "${SCRIPT_DIR}/sddm/install-sddm.sh" --switch

echo "==> [5/6] Setting graphical.target and Hyprland as default session"
sudo systemctl set-default graphical.target

# Pre-seed SDDM last user & Hyprland session for first boot
sudo mkdir -p /var/lib/sddm
sudo tee /var/lib/sddm/state.conf >/dev/null <<EOF
[Last]
Session=/usr/share/wayland-sessions/hyprland.desktop
User=${TARGET_USER}
EOF
sudo chown -R sddm:sddm /var/lib/sddm 2>/dev/null || true

# Also set AccountsService default session if present
if [[ -d /var/lib/AccountsService/users ]]; then
    sudo mkdir -p /var/lib/AccountsService/users
    if [[ -f "/var/lib/AccountsService/users/${TARGET_USER}" ]]; then
        if grep -q '^Session=' "/var/lib/AccountsService/users/${TARGET_USER}"; then
            sudo sed -i 's/^Session=.*/Session=hyprland/' "/var/lib/AccountsService/users/${TARGET_USER}"
        else
            echo "Session=hyprland" | sudo tee -a "/var/lib/AccountsService/users/${TARGET_USER}" >/dev/null
        fi
    fi
fi

echo "==> [6/6] Verifying installation"
systemctl is-enabled sddm.service
ls -la /etc/systemd/system/display-manager.service
ls -la /usr/share/wayland-sessions/hyprland.desktop

echo ""
echo "Setup complete! Reboot to launch SDDM (hyprland-macos) with Hyprland + Noctalia as default."
