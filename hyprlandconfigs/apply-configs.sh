#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/.config/hypr-backup-$(date +%Y%m%d-%H%M%S)"
WITH_PACKAGES=false

usage() {
    cat <<EOF
Usage: $(basename "$0") [--with-packages]

Deploys Hyprland, Noctalia, Kitty, Qt6ct/Qt5ct (Dolphin dark mode), and
systemd environment.d configs to ~/.config and live-reloads active services.

Options:
  --with-packages   Install Kitty, Dolphin, Qt6ct/Qt5ct, Breeze icons, and fonts via dnf first.
  -h, --help        Show this help message.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --with-packages)
            WITH_PACKAGES=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [[ "${WITH_PACKAGES}" == true ]]; then
    echo "==> Installing Kitty, Dolphin, Qt theming, icon, and font packages"
    sudo dnf install -y \
        kitty \
        dolphin \
        qt6ct \
        qt5ct \
        breeze-icon-theme \
        kf6-breeze-icons \
        jetbrains-mono-fonts \
        google-noto-sans-fonts
fi

echo "==> Backing up and deploying configs to ~/.config"
mkdir -p "${BACKUP_DIR}" "${HOME}/.config" "${HOME}/.config/environment.d"

for dir in hypr noctalia kitty qt6ct qt5ct; do
    if [[ -d "${HOME}/.config/${dir}" ]]; then
        cp -a "${HOME}/.config/${dir}" "${BACKUP_DIR}/${dir}"
    fi
    rm -rf "${HOME}/.config/${dir}"
    cp -a "${SCRIPT_DIR}/configs/${dir}" "${HOME}/.config/${dir}"
done

# Expand portable __HOME__ placeholder in qt6ct/qt5ct configs
for qtconf in "${HOME}/.config/qt6ct/qt6ct.conf" "${HOME}/.config/qt5ct/qt5ct.conf"; do
    if [[ -f "${qtconf}" ]]; then
        sed -i "s|__HOME__|${HOME}|g" "${qtconf}"
    fi
done

# Merge environment.d/qt.conf without removing other user environment files
if [[ -f "${HOME}/.config/environment.d/qt.conf" ]]; then
    mkdir -p "${BACKUP_DIR}/environment.d"
    cp -a "${HOME}/.config/environment.d/qt.conf" "${BACKUP_DIR}/environment.d/qt.conf"
fi
cp -a "${SCRIPT_DIR}/configs/environment.d/qt.conf" "${HOME}/.config/environment.d/qt.conf"

chmod +x "${HOME}/.config/hypr/startup-apps.sh"
echo "    Previous user configs backed up to ${BACKUP_DIR}"

echo "==> Applying live session updates (if active)"
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user set-environment QT_QPA_PLATFORMTHEME=qt6ct 2>/dev/null || true
fi
if command -v dbus-update-activation-environment >/dev/null 2>&1; then
    dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME=qt6ct 2>/dev/null || true
fi
if command -v hyprctl >/dev/null 2>&1 && pgrep -x Hyprland >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
    echo "    Reloaded Hyprland"
fi
if pgrep -x kitty >/dev/null 2>&1; then
    pkill -USR1 -x kitty 2>/dev/null || true
    echo "    Reloaded Kitty"
fi

echo "==> Configs applied successfully!"
echo "    Reopen Dolphin (Super+E) to apply the Noctalia dark theme."
