---
title: Login screen
description: Set up the crux greetd login screen.
---

crux has its own [greetd](https://sr.ht/~kennylevinsen/greetd/) login screen, drawn with the same components and theme as the desktop. It runs in a small Hyprland instance as the `greeter` user, and needs the AUR package, `greetd` and `sudo`.

1. Point greetd at it:

    ```sh
    sudo cp /usr/share/crux/greetd/config.toml /etc/greetd/config.toml
    ```

2. Optional: put your monitor layout and GPU environment in `/etc/greetd/crux-local.lua`, written like your Hyprland config. Without it, every monitor runs at its preferred mode.

    ```lua
    hl.monitor({ output = "DP-1", mode = "1920x1080@100", position = "auto", scale = 1, transform = 3 })
    hl.env("GBM_BACKEND", "nvidia-drm")
    ```

3. Turn on **Look → Wallpaper colors → Login screen** in settings, so every theme change copies the wallpaper and colors over.

4. Switch display managers and reboot (swap `sddm` for yours):

    ```sh
    sudo systemctl disable sddm && sudo systemctl enable greetd
    ```

To preview it in a running session, run `qs -p /etc/xdg/quickshell/crux/greeter.qml`. It never logs anyone in, and Escape closes it.

If it doesn't come up after the reboot, press Ctrl+Alt+F3, log in on the TTY and switch back with `sudo systemctl disable greetd && sudo systemctl enable sddm`.
