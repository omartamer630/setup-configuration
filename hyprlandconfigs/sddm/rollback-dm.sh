#!/usr/bin/env bash
set -euo pipefail

TARGET_DM="${1:-greetd}" # 'greetd' (previous active DM) or 'gdm'

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo: sudo $0 [greetd|gdm]"
    exit 1
fi

echo "==> Stopping and disabling SDDM"
systemctl stop sddm.service || true
systemctl disable sddm.service || true

if [[ "${TARGET_DM}" == "gdm" ]]; then
    echo "==> Enabling GDM"
    systemctl enable gdm.service
    systemctl start gdm.service
else
    echo "==> Restoring greetd (previous active display manager)"
    systemctl enable greetd.service
    systemctl start greetd.service
fi
