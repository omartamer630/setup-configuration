#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/.config/hypr-backup-$(date +%Y%m%d-%H%M%S)"

echo "==> [1/4] Enabling required Fedora COPR repositories"
sudo dnf copr enable -y lionheartp/Hyprland
sudo dnf copr enable -y leloubil/wl-clip-persist

echo "==> [2/4] Installing Hyprland, Noctalia, Kitty, and SDDM packages"
sudo dnf install -y \
    hyprland \
    hyprpolkitagent \
    hyprshot \
    hyprland-guiutils \
    xdg-desktop-portal-hyprland \
    noctalia \
    noctalia-hyprland-meta \
    kitty \
    wl-clip-persist \
    sddm \
    sddm-wayland-generic \
    qt6-qt5compat \
    qt6-qtdeclarative

echo "==> [3/4] Deploying user configs to ~/.config/{hypr,noctalia,kitty}"
mkdir -p "${BACKUP_DIR}" "${HOME}/.config"
for dir in hypr noctalia kitty; do
    if [[ -d "${HOME}/.config/${dir}" ]]; then
        cp -a "${HOME}/.config/${dir}" "${BACKUP_DIR}/${dir}"
    fi
    rm -rf "${HOME}/.config/${dir}"
    cp -a "${SCRIPT_DIR}/configs/${dir}" "${HOME}/.config/${dir}"
done
chmod +x "${HOME}/.config/hypr/startup-apps.sh"
echo "    Previous user configs backed up to ${BACKUP_DIR}"

echo "==> [4/4] Installing SDDM hyprland-macos theme and enabling SDDM"
sudo "${SCRIPT_DIR}/sddm/install-sddm.sh" --switch

echo ""
echo "Setup complete. Reboot to launch SDDM with the hyprland-macos theme and Hyprland + Noctalia."
