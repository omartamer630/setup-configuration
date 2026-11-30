#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="${SCRIPT_DIR}/hyprland-macos"
THEME_DST="/usr/share/sddm/themes/hyprland-macos"
CONF_SRC="${SCRIPT_DIR}/10-hyprland-macos.conf"
CONF_DST="/etc/sddm.conf.d/10-hyprland-macos.conf"
BACKUP_DIR="/var/backups/dm-migration-$(date +%Y%m%d-%H%M%S)"

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo: sudo $0 [--switch]"
    exit 1
fi

echo "==> [1/6] Backing up current display manager configs to ${BACKUP_DIR}"
mkdir -p "${BACKUP_DIR}"
[[ -d /etc/greetd ]] && cp -a /etc/greetd "${BACKUP_DIR}/greetd"
[[ -d /etc/gdm ]] && cp -a /etc/gdm "${BACKUP_DIR}/gdm"
[[ -L /etc/systemd/system/display-manager.service ]] && \
    readlink -f /etc/systemd/system/display-manager.service > "${BACKUP_DIR}/display-manager.target"
echo "    Backup saved to ${BACKUP_DIR}"

echo "==> [2/6] Installing SDDM and Wayland greeter support (keeping GDM & greetd installed)"
dnf install -y sddm sddm-wayland-generic

echo "==> [3/6] Verifying installed SDDM version"
rpm -q sddm sddm-wayland-generic

echo "==> [4/6] Installing custom theme to ${THEME_DST}"
rm -rf "${THEME_DST}"
cp -a "${THEME_SRC}" "${THEME_DST}"
chown -R root:root "${THEME_DST}"
find "${THEME_DST}" -type d -exec chmod 755 {} +
find "${THEME_DST}" -type f -exec chmod 644 {} +

# Copy user avatar if AccountsService icon exists and is readable by sddm
if [[ -f /var/lib/AccountsService/icons/omartamer ]]; then
    chmod 644 /var/lib/AccountsService/icons/omartamer || true
fi

if command -v restorecon >/dev/null 2>&1; then
    restorecon -Rv "${THEME_DST}" >/dev/null
fi

echo "==> [5/6] Installing SDDM drop-in configuration to ${CONF_DST}"
mkdir -p /etc/sddm.conf.d
cp -a "${CONF_SRC}" "${CONF_DST}"
chmod 644 "${CONF_DST}"
if command -v restorecon >/dev/null 2>&1; then
    restorecon -v "${CONF_DST}" >/dev/null
fi

echo "==> [6/6] Validating Wayland sessions"
ls -la /usr/share/wayland-sessions/

if [[ "${1:-}" == "--switch" ]]; then
    echo "==> Switching display manager: greetd -> sddm (keeping GDM & greetd installed)"
    systemctl disable greetd.service || true
    systemctl disable gdm.service || true
    systemctl enable sddm.service
    echo "    Done. Reboot or run 'sudo systemctl start sddm' from a TTY when ready."
else
    echo ""
    echo "SDDM and theme are installed and configured, but display-manager.service was NOT switched yet."
    echo "1. Test the theme UI safely inside your current session:"
    echo "   sddm-greeter-qt6 --test-mode --theme ${THEME_DST}"
    echo "2. When satisfied, switch to SDDM:"
    echo "   sudo $0 --switch"
fi
