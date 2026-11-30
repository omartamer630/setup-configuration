# Hyprland + Noctalia + SDDM (`hyprland-macos`) Setup

Complete reproducible configuration for Omar's Fedora Linux desktop (Hyprland 0.57 + Noctalia 5.4 + Kitty + custom Qt 6 SDDM theme).

## Directory Layout

```text
hyprlandconfigs/
├── install.sh                 # Full automated installer (repos, packages, dotfiles, SDDM)
├── configs/
│   ├── hypr/                  # Hyprland configs (hyprland.lua, noctalia.lua, startup-apps.sh, etc.)
│   ├── noctalia/              # Noctalia shell configuration (noctalia-full-config.toml)
│   └── kitty/                 # Kitty terminal config & Noctalia theme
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
