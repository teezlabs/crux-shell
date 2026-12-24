---
title: IPC
description: Every qs ipc target crux exposes, for keybinds and scripts.
---

Everything crux opens or toggles can be driven from a keybind or a script through Quickshell's IPC:

```sh
qs ipc -c crux call <target> <function> [args...]
```

`qs ipc -c crux show` lists every target and function on your machine.

## Binding a key

In your Hyprland Lua config:

```lua
local ipc = "qs ipc -c crux call"
hl.bind("SUPER + A", hl.dsp.exec_cmd(ipc .. " launcher toggle"))
hl.bind("SUPER + comma", hl.dsp.exec_cmd(ipc .. " settings toggle"))
```

## Panels and popups

These targets all have the same four functions:

| Function | Does |
| --- | --- |
| `toggle` | Open it, or close it if it's open |
| `open` | Open it |
| `close` | Close it |
| `openTab <tab>` | Open it on a given page. Only `settings` has pages (see [Settings → Page ids](/crux-shell/docs/reference/settings/#page-ids)); elsewhere it does nothing |

They open on the focused monitor. Each one also has a per-monitor target, `<name>_<output>` (for example `controlCenter_DP-1`), that always opens on that monitor.

| Target | Opens |
| --- | --- |
| `launcher` | App launcher |
| `controlCenter` | Control Center |
| `settings` | Settings panel |
| `wallpaperBrowser` | Wallpaper browser |
| `notificationHistory` | Notification history |
| `calendar` | Calendar |
| `weather` | Weather forecast |
| `mediaPlayer` | Media player |
| `sound` | Output volume and devices |
| `microphone` | Input volume and devices |
| `wifi` | Wi-Fi networks |
| `bluetooth` | Bluetooth devices |
| `battery` | Battery and power profile |
| `brightness` | Brightness |
| `systemStats` | CPU, memory, disk and temperatures |
| `clipboard` | Clipboard history |
| `hue` | Philips Hue lights, while that plugin is on |
| `claudeUsage` | Claude usage |
| `whatsNew` | What changed in this version |
| `setupWizard` | The first-run setup walkthrough |
| `power` | Session menu (lock, suspend, log out, reboot, shut down) |

Example: `qs ipc -c crux call settings openTab audio`

## Actions

| Target | Function | Does | Returns |
| --- | --- | --- | --- |
| `lockscreen` | `lock` | Lock the screen | |
| `volume` | `increase`, `decrease` | Step the output volume (step size is in Settings → Sound & Display → Volume) | |
| `volume` | `muteOutput` | Toggle output mute | |
| `darkMode` | `toggle`, `status` | Switch or report light/dark | `dark` or `light` |
| `darkMode` | `set <mode>` | `light`, or anything else for dark | new mode |
| `nightLight` | `on`, `off`, `status` | Night light on its schedule, or off | `on`, `off` or `forced` |
| `nightLight` | `cycle` | off → on → forced on now → off | new state |
| `keepAwake` | `toggle`, `on`, `off`, `status` | Stop the screen from idling | `on` or `off` |
| `gameMode` | `toggle`, `on`, `off`, `status` | Turn off animations, blur and shadows and switch to performance, or put it all back | `on` or `off` |
| `powerProfile` | `cycle`, `current` | Switch or report the power profile | `power-saver`, `balanced` or `performance` |
| `powerProfile` | `set <name>` | `power-saver`, `balanced` or `performance` | new profile |
| `theme` | `schemes` | List the color presets | one per line |
| `theme` | `scheme <name>` | Apply a color preset by name | |
| `theme` | `current` | Report the preset in use | name, or `(wallpaper colors)` |
| `looks` | `list` | List saved looks | one name per line |
| `looks` | `apply <name>` | Switch to a saved look: wallpaper, colors and bar | `ok`, or an error |
| `looks` | `save <name>` | Save the current look, replacing one with the same name | |
| `wallpaper` | `set <path>` | Set the wallpaper, and re-theme from it if auto-theme is on | |
| `wallpaper` | `retheme <scheme> <index>` | Regenerate colors from the current wallpaper with a matugen scheme (`scheme-content`, `scheme-expressive`, `scheme-fidelity`, …) and source-color index | |
| `desktopWidgets` | `toggleEdit`, `startEdit`, `stopEdit` | Edit the desktop widget layout | |
| `updates` | `check` | Recount pending package updates now | |

Examples:

```sh
qs ipc -c crux call wallpaper set ~/Pictures/walls/forest.png
qs ipc -c crux call theme scheme "Tokyo Night"
qs ipc -c crux call powerProfile set performance
```
