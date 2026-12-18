---
title: Settings
description: Where settings live, page ids, and the settings that read files you write.
---

Everything is set in the settings panel (`SUPER + ,` if you bind it, or `qs ipc -c crux call settings toggle`). Press `/` in the panel to search every setting.

The panel saves to `~/.config/crux/settings.json` as you change things. You shouldn't need to edit that file by hand, and edits made while crux is running may be overwritten.

## Page ids

`qs ipc -c crux call settings openTab <id>` opens the panel on a page. Subtabs are listed for reference; they're picked inside the panel.

| Section | Page | Id | Subtabs |
| --- | --- | --- | --- |
| | Home | `home` | |
| Personalize | Look | `look` | Wallpaper, Wallpaper colors, Color presets, Fonts & corners, Transition |
| | Bar | `bar` | Layout, Appearance, Monitors, Widgets |
| | Desktop | `desktopWidgets` | General, Clock, Music, Weather |
| Shell | Control Center | `controlCenter` | Tiles, Shortcuts, Cards |
| | Launcher & Clipboard | `launcher` | |
| | Notifications | `notifications` | General, Duration, History, Volume overlay |
| System | Sound & Display | `soundDisplay` | Volume, Audio devices, Media, Monitors, Brightness, Night light |
| | Network & Devices | `devices` | Wi-Fi, Bluetooth, VPN, Hue, Keyboard & scrolling |
| | Lock & Power | `lockPower` | Lock screen, Unlocking, Lock monitors, Idle, Idle commands, Power menu |
| | Advanced | `advanced` | Region, Keybinds, System stats, Updates, Hooks, Plugins |
| | About | `about` | |

These ids open a subtab directly: `general`, `appearance`, `wallpaper`, `osd`, `audio`, `display`, `connections`, `peripherals`, `systemMonitor`, `updates`, `lockScreen`, `idle`, `sessionMenu`, `hooks` and `plugins`. They were pages of their own in 0.5.2 and earlier.

## Launcher prefixes

Settings → Launcher & Clipboard. Typing a prefix first switches what the launcher searches. Set a prefix to empty to turn that mode off.

| Default | Mode |
| --- | --- |
| `>` | Run the rest as a shell command (`sh -c`) |
| `@` | Your `~/.ssh/config` hosts. Enter opens `ssh <host>` in the SSH terminal (default `kitty -e`). Anything that isn't a host is offered as `ssh <what you typed>` |
| `?` | Web search, with `{}` in the search URL replaced by your terms. A domain like `?example.com` also gets an "Open" row |

Typing a sum with no prefix (`12*4.5`) shows the answer, and Enter copies it.

## Color presets

Look → Color presets lists the built-in presets. To add your own, drop a JSON file into `Assets/ColorSchemes/` in the crux directory and it shows up in the picker. Copy an existing file there for the format.

## Window corners

Look → Fonts & corners chooses which window corners Hyprland cuts, through a shader override. The cut follows Hyprland's `decoration:rounding` (`rounding = 30` cuts about 14px), so keep rounding above 0. Turning window corners off restores Hyprland's stock shaders.

## Hooks

Advanced → Hooks → Hooks runs your own shell commands (through `sh -lc`) when something happens. The master switch is on Advanced → Hooks → General.

| Hook | When | Placeholders |
| --- | --- | --- |
| Startup | Once, when crux finishes booting | |
| Wallpaper | The wallpaper changes | `$1` path, `$2` screen name, `$3` `dark` or `light` |
| Color generation | matugen regenerates colors | `$1` `dark` or `light` |
| Dark mode | Light/dark switches | `$1` `true` or `false` |
| Lock / unlock | The screen locks or unlocks | `$1` `lock` or `unlock` |
| Session | Before a session menu action | the action name is added as an argument. A custom action's name is lowercased, with `-` for anything but letters and digits |

Example: `notify-send "new wallpaper" "$1 on $2"`

## Session menu

Lock & Power → Power menu renames the built-in actions (the lock screen's buttons follow) and adds your own. A custom action has a name, an optional one-character key and a shell command, run with `sh -c`. It's shown before Reboot, and never on the lock screen. For example, to boot into Windows once on a UEFI dual boot, with `0000` being the Windows entry in `efibootmgr`:

```
sudo -n efibootmgr --bootnext 0000 && systemctl reboot
```

`sudo -n` needs a sudoers rule that allows that exact command.

## Plugins

A plugin adds your own widgets to crux. Make a directory `~/.config/crux/plugins/<name>/` with:

- `manifest.json`: at least `{"id": "my-widget", "label": "My widget"}`
- at least one of the files below. They can use other `.qml` files in the same folder

| File | Where it goes | Turn it on in |
| --- | --- | --- |
| `Widget.qml` | The bar, loaded like a built-in widget | Bar → Widgets |
| `ControlCenter.qml` | A card in the Control Center, above the notifications | Control Center → Cards |
| `Desktop.qml` | A card on the desktop that moves and resizes like the built-in ones | Desktop → General |

It then shows up in Advanced → Plugins → Installed. Press Rescan there after adding a file.

Crux fills in these properties if the file's root item declares them:

- `ControlCenter.qml`: `property var screen`, and `property bool active`, true while the card is on screen. Only poll while it's true. A `signal requestClose` closes the Control Center. Use a `CcCard` (from `qs.Modules.ControlCenter`) as the root to match the other cards, and set its `implicitHeight` to 0 to hide it
- `Desktop.qml`: `property var screen`, and `property bool covered`, true while windows hide the desktop. Crux draws the card around it, so the root only needs an `implicitWidth` and `implicitHeight`

Advanced → Plugins → Sources takes git repos to browse in Available. A source needs a `registry.json` at its root, `{"plugins": [{"id": "...", "label": "...", "description": "..."}]}`, with each plugin in a subdirectory named after its id.
