<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/logo-dark.svg">
  <img src=".github/logo-light.svg" alt="crux" height="72">
</picture>

<img src=".github/screenshot.png" alt="crux with a floating top bar, and a floating vertical bar with the calendar drawer open" width="800">

<h4>Sharp by design.</h4>

![GitHub Repo stars](https://img.shields.io/github/stars/teezlabs/crux-shell?style=for-the-badge&logo=github&color=pink)
![GitHub commit activity](https://img.shields.io/github/commit-activity/t/teezlabs/crux-shell?style=for-the-badge&logo=github&color=lightgreen) <br>
![Static Badge](https://img.shields.io/badge/hypr-crux-lightblue?style=for-the-badge)
[![0ver](https://img.shields.io/github/v/release/teezlabs/crux-shell?style=for-the-badge&label=0ver&color=orange)](https://0ver.org)

</div>

> [!WARNING]
> This is my personal daily driver. It changes under me without warning, and every corner gets chamfered whether you like it or not.

## Features

**Bar**
- Sits on any edge, per monitor, as a docked strip or a floating outlined pill
- 37 widgets: workspaces, clock, media, tray, audio, network, Bluetooth, battery, system stats, updates and more
- Long-press and drag to reorder widgets, including between sections
- Widget drawers open joined to the bar's outline, or unfold straight out of the widget on a floating bar
- A wallpaper backdrop hides windows that a scrolling layout parks off-screen

**Desktop**
- Control Center: toggle tiles, quick actions (screenshot, recording, color picker, clipboard), audio and brightness, media, weather, system gauges, a homelab status card and recent notifications
- Weather popup with a 24-hour temperature curve and the week ahead, from Open-Meteo with no API key
- Game mode: turns off Hyprland's animations, blur and shadows and switches to the performance profile, then puts it all back
- App launcher with fuzzy search, a run-command prefix and an inline calculator
- Notifications with history and do-not-disturb, a volume OSD and a session menu
- Built-in lock screen, polkit agent and idle handling (screen off, lock, suspend)
- Night light, clipboard history and Philips Hue control
- A settings panel for everything, with search (press `/`)

**Theming**
- Wallpaper browser: your local folder as slanted slices, or Wallhaven search as a grid
- A matugen palette from your wallpaper, in light or dark, or a preset: Ayu, Catppuccin, Dracula, Eldritch, Everforest, Gruvbox, Kanagawa, Mocha, Nord, Rosé Pine, Tokyo Night
- The palette is pushed into Hyprland, GTK, Qt and the [apps listed below](#theming-other-apps)
- Chamfered window corners through Hyprland shader overrides, with a choice of which corners are cut

<div align="center">
<img src=".github/screenshot-3.png" alt="the weather popup with its 24-hour curve and 7-day ranges, and the Control Center with toggle tiles, shortcuts, audio, weather, stats and the homelab card" width="800">
<br><br>
<img src=".github/screenshot-2.png" alt="the wallpaper browser's slice strip, and the settings panel's Bar page with its icon sidebar" width="800">
</div>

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
yay -S crux-shell-git
qs -c crux
```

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

## Configuration

Everything is in the settings panel. It saves to `~/.config/crux/settings.json`, which you shouldn't need to edit.

- **Color presets:** drop a JSON file into `Assets/ColorSchemes/` and it shows up in the picker. Copy an existing one for the format
- **Window corners:** the cut follows Hyprland's `decoration:rounding` (`rounding = 30` cuts about 14px), so keep it above 0. Turning window corners off restores Hyprland's stock shaders
- **Plugins:** put a `manifest.json` and a `Widget.qml` in `~/.config/crux/plugins/<name>/`. No marketplace

### Theming other apps

crux writes a theme for each of these on every wallpaper change. Point the app at it once:

| App | Setup | Live reload |
| --- | --- | --- |
| kitty | `include themes/crux.conf` in `kitty.conf`, after any other theme include | Yes |
| Neovim | Install [base16-nvim](https://github.com/RRethy/base16-nvim) and call `require('matugen').setup()` | Yes |
| cava | `theme = 'crux'` under `[color]` in `~/.config/cava/config` | Yes |
| yazi | `dark = "crux"` and `light = "crux"` under `[flavor]` in `~/.config/yazi/theme.toml` | No, reopen it |
| btop | `color_theme = "crux"` in `btop.conf`, or pick crux in btop's options | No, reopen it |
| starship, Discord (Vesktop, BetterDiscord) | Nothing | — |

## Keybinds

Everything crux opens can be bound through Quickshell's IPC, and opens on the focused monitor:

```sh
qs ipc -c crux call launcher toggle
qs ipc -c crux call controlCenter toggle
qs ipc -c crux call settings toggle
qs ipc -c crux call wallpaperBrowser toggle
qs ipc -c crux call lockscreen lock
qs ipc -c crux call darkMode toggle
qs ipc -c crux call volume increase
```

`qs ipc -c crux show` lists every target.

## Login screen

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

3. Turn on **Wallpaper → Theme → Login screen** in settings, so every theme change copies the wallpaper and colors over.

4. Switch display managers and reboot (swap `sddm` for yours):

    ```sh
    sudo systemctl disable sddm && sudo systemctl enable greetd
    ```

To preview it in a running session, run `qs -p /etc/xdg/quickshell/crux/greeter.qml`. It never logs anyone in, and Escape closes it.

If it doesn't come up after the reboot, press Ctrl+Alt+F3, log in on the TTY and switch back with `sudo systemctl disable greetd && sudo systemctl enable sddm`.

<div align="center">

<sub>made with ~~Claude~~ love</sub>

</div>
