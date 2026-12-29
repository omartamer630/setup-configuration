# Hyprland + Noctalia + SDDM (`hyprland-macos`) Setup

Complete reproducible configuration for Omar's Fedora Linux desktop (Hyprland 0.57 + Noctalia 5.4 + styled Kitty + Dolphin Qt dark mode + custom Qt 6 SDDM theme).

## Directory Layout

```text
hyprlandconfigs/
├── install.sh                 # Full automated installer (repos, packages, dotfiles, SDDM)
├── apply-configs.sh           # Deploy/sync user configs only (Hyprland, Kitty, Noctalia, Qt dark mode) & live-reload
├── configs/
│   ├── hypr/                  # Hyprland configs (hyprland.lua, noctalia.lua, us_ara_ctrl.xkb, startup-apps.sh, etc.)
│   ├── noctalia/              # Noctalia shell configuration (noctalia-full-config.toml)
│   ├── kitty/                 # Styled Kitty terminal config & Noctalia color theme
│   ├── qt6ct/                 # Qt 6 theming config & Noctalia dark color scheme (for Dolphin & Qt6 apps)
│   ├── qt5ct/                 # Qt 5 theming config & Noctalia dark color scheme
│   └── environment.d/         # Session environment drop-in (QT_QPA_PLATFORMTHEME=qt6ct)
└── sddm/
    ├── 10-hyprland-macos.conf # SDDM drop-in configuration (/etc/sddm.conf.d/)
    ├── install-sddm.sh        # SDDM + theme installer (backs up existing DM, keeps GDM/greetd)
    ├── rollback-dm.sh         # TTY rollback script (restore greetd or gdm)
    └── hyprland-macos/        # Custom Qt 6 QML SDDM theme
```

## Fresh Machine Install

```bash
./install.sh
```

## Apply Configs Only (Existing Setup)

Deploys Hyprland, Noctalia, Kitty, Qt6ct/Qt5ct (Dolphin dark mode), and `environment.d/qt.conf` with automatic backup and live reload:

```bash
./apply-configs.sh                 # Configs only
./apply-configs.sh --with-packages # Also install Kitty, Dolphin, qt6ct/qt5ct, Breeze icons & fonts
```

## SDDM Only (Theme + Switch)

```bash
sudo ./sddm/install-sddm.sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/hyprland-macos
sudo ./sddm/install-sddm.sh --switch
```

## Rollback Display Manager (from TTY `Ctrl + Alt + F3`)

```bash
sudo ./sddm/rollback-dm.sh greetd   # or 'gdm'
```
