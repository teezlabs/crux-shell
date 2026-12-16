---
title: Install
description: What crux needs and how to install it.
---

## Requirements

- [Hyprland](https://hyprland.org) with a **Lua config** (`hyprland.lua`). crux dispatches in Lua syntax, so with a classic `hyprland.conf` the bar can't switch workspaces
- [Quickshell](https://quickshell.org)
- `matugen`, `brightnessctl`, `wlsunset`, `cliphist`, `wl-clipboard`, `playerctl`, `networkmanager`, `bluez`, `python`, `git`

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
