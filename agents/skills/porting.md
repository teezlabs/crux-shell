# Porting From noctalia

Read this before bringing a feature over from another shell.

## Get the source

- **noctalia-shell:** `~/dev/noctalia-shell`

## What to copy and what to rebuild

- **Copy verbatim:** plain JS helpers (parsing, sorting, formatting) with no framework ties
- **Copy and rename:** CLI scripts that don't call other scripts from the source shell. Check with `grep -n "source " <script>` first, then rename to `crux-*`
- **Rebuild:** panels and widgets built on the source shell's own UI kit. Read them for the data flow (which `Quickshell.*` service, which calls, in what order), then rebuild the UI on crux's `Widgets/` kit
- **Never import** another shell's UI kit or commons wholesale

## Fitting it into crux

- Body goes in a popup ([`popups.md`](popups.md)), icon goes on the bar ([`bar-widgets.md`](bar-widgets.md)), hardware goes in `Services/`
- Swap the source's colors, sizes and durations for `Colors` and `Tokens`
- Replace legacy `hyprctl dispatch` verbs with Lua `hl.dsp.*` calls ([`docs/hyprland.md`](../../docs/hyprland.md))
- Record why you diverged from the source in [`docs/design-notes.md`](../../docs/design-notes.md)
