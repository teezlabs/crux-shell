---
title: crux docs
description: Docs for crux, a Quickshell desktop shell for Hyprland.
---

crux is a desktop shell for [Hyprland](https://hyprland.org), built on [Quickshell](https://quickshell.org): a bar, Control Center, launcher, notifications, lock screen and login screen, all themed from your wallpaper.

Most of crux is set up from its settings panel, which has search (press `/`). These pages cover what the panel doesn't:

- **[Install](/crux-shell/docs/guides/install/):** requirements, the AUR package, and starting crux with Hyprland
- **[Login screen](/crux-shell/docs/guides/login-screen/):** the greetd greeter
- **[IPC](/crux-shell/docs/reference/ipc/):** every `qs ipc` target, for keybinds and scripts
- **[Settings](/crux-shell/docs/reference/settings/):** page ids, launcher prefixes, hooks, plugins, color presets and window corners

crux changes often. If a page disagrees with the running shell, `qs ipc -c crux show` and the settings panel win.
