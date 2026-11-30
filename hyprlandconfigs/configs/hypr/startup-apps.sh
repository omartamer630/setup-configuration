#!/bin/bash
sleep 2

launch() {
    local ws="$1" pattern="$2"
    shift 2
    hyprctl dispatch "hl.dsp.focus({ workspace = $ws })"
    "$@" >/dev/null 2>&1 &
    # استنى لحد ما الـ window تظهر (بحد أقصى 20 ثانية)
    for _ in $(seq 1 40); do
        hyprctl clients | grep -i "class:" | grep -qi "$pattern" && break
        sleep 0.5
    done
    sleep 1
}

launch 1 kitty    kitty
launch 2 obsidian flatpak run md.obsidian.Obsidian
launch 3 zen      flatpak run app.zen_browser.zen
launch 4 code     flatpak run com.visualstudio.code
launch 5 discord  flatpak run com.discordapp.Discord

hyprctl dispatch "hl.dsp.focus({ workspace = 1 })"
