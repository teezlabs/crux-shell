---
title: Install
description: What crux needs and how to install it.
---

## Requirements

- [Hyprland](https://hyprland.org) with a **Lua config** (`hyprland.lua`). crux dispatches in Lua syntax, so with a classic `hyprland.conf` the bar can't switch workspaces
- [Quickshell](https://quickshell.org)
- `matugen`, `brightnessctl`, `wlsunset`, `cliphist`, `wl-clipboard`, `playerctl`, `networkmanager`, `bluez`, `python`, `git`, `rtkit`

Optional:

| Package | For |
| --- | --- |
| `lm_sensors` | CPU temperature in the Control Center |
| `wf-recorder` | Screen recording |
| `hyprpicker` | Color picker |
| `imagemagick` | Cached thumbnails, so the wallpaper browser opens fast |

## Install

From the AUR:

```sh
yay -S crux-shell
qs -c crux
```

`crux-shell` is the latest release. `crux-shell-git` builds the newest code from `main` instead.

Or by hand:

```sh
git clone https://github.com/teezlabs/crux-shell ~/.config/quickshell/crux
qs -c crux
```

To start it with Hyprland, add this to your Lua config:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c crux")
end)
```

Don't autostart another polkit agent, such as `hyprpolkitagent`, next to crux. Only one can run, and if the other starts first, crux's password prompt never shows.

## Updating

```sh
yay -Syu            # crux-shell
yay -Syu --devel    # crux-shell-git
```

Then restart crux, or log out and back in. Its hot reload can fail while the package is being replaced, which leaves the old version running.

To switch between the two packages, install the other one and let yay remove the first. Your settings in `~/.config/crux` stay.
