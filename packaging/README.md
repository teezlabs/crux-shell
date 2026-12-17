# Packaging

Crux has two AUR packages, both built from the `PKGBUILD` here and published by GitHub Actions:

| Package | Builds | Published by |
| --- | --- | --- |
| `crux-shell` | the latest release | `release.yml`, after each release |
| `crux-shell-git` | the latest `main` | `aur-publish.yml`, when `PKGBUILD` changes on `main` |

`stable-pkgbuild.sh` turns the `PKGBUILD` into the `crux-shell` one. Don't edit either package on the AUR: the next publish overwrites it.

To test a change to the `PKGBUILD`, push your branch, point `source` at it temporarily (`#branch=<name>`), and run `makepkg -si` in this folder.

Both workflows push with the `AUR_SSH_KEY` repository secret. If a publish fails, re-run its workflow from the Actions tab.
