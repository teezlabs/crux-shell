# Contributing to crux

Bug reports, fixes and ideas are welcome. crux is one person's daily driver, so a change can be turned down because it doesn't fit, even when the code is good. For anything bigger than a fix, open an issue first so you don't build something that won't be merged.

**License:** crux has no license right now, so the usual open-source permissions don't apply. If that matters for what you want to do, ask in an issue before you start.

## Reporting a bug

Use the [bug report form](https://github.com/teezlabs/crux-shell/issues/new?template=bug.yml). It asks for versions and the log, which is usually where the answer is. Check the log for anything private before you paste it.

## Running crux from a clone

Install the requirements from the [README](README.md#requirements), fork the repo, then:

```sh
git clone https://github.com/<you>/crux-shell
cd crux-shell
pkill -f '^qs -c crux'    # stop the installed crux, if it's running
qs -p .
```

- Your bar, notifications and lock screen go away while crux is stopped. Keep a terminal open, and press Ctrl+C then run `qs -c crux` to go back to the installed one
- The clone uses your real settings in `~/.config/crux`. Back that folder up before working on settings
- crux reloads when you save a file, but that doesn't cover everything. Restart it before you trust a result

## Making a change

1. Branch from `main` and keep the pull request to one change
2. Follow the [Style](AGENTS.md#style) section of `AGENTS.md`. The short version: two spaces, short comments, and colors, sizes and durations from `Colors` and `Tokens` instead of hardcoded values
3. Write commit subjects in lowercase that say what changes for the user, such as `add a do-not-disturb quick toggle`
4. Don't change `pkgver` in `packaging/PKGBUILD`. Merging a higher version publishes a release

`AGENTS.md` and `agents/skills/` are written for AI coding agents, but the guides work for people too. Skip the parts about the maintainer's own machines.

| Working on | Read |
| --- | --- |
| Anything | [Architecture](docs/architecture.md) and [QML gotchas](docs/qml-gotchas.md) |
| Bar widgets | [bar-widgets.md](agents/skills/bar-widgets.md) |
| Popups and panels | [popups.md](agents/skills/popups.md) |
| Settings | [settings.md](agents/skills/settings.md) |
| Anything visual | [Look and feel](docs/look-and-feel.md) |
| Root access, polkit or the lock screen | [privileged.md](agents/skills/privileged.md) |

Only want a widget for yourself? A plugin in `~/.config/crux/plugins/` may be all you need.

## Testing

There is no automated test suite; CI only checks that the version doesn't go backwards. Before you open a pull request:

1. Start crux and read its output. It should reach `Configuration Loaded`, and your change shouldn't add `WARN` or `ERROR` lines
2. Use the thing you changed. For bar widgets, try a horizontal and a vertical bar
3. Take a screenshot of anything visual, before and after if it changes something that already exists

Be careful with the lock screen and password prompt: failed or cancelled attempts can lock your account for a while.

## AI-assisted changes

They're fine, as long as you have run the change yourself and can explain it.
