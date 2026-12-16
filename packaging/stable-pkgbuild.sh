#!/bin/bash
# Turns the crux-shell-git PKGBUILD on stdin into the one for crux-shell, which builds a tagged release.
# Usage: stable-pkgbuild.sh <version> <sha256 of the release tarball> < PKGBUILD
set -euo pipefail

version=$1
sha256=$2

out=$(sed \
  -e 's/^pkgname=crux-shell-git$/pkgname=crux-shell/' \
  -e "s/^pkgver=.*/pkgver=$version/" \
  -e "/^provides=('crux-shell')\$/d" \
  -e "s/^conflicts=('crux-shell')\$/conflicts=('crux-shell-git')/" \
  -e "s|^source=.*|source=(\"\$pkgname-\$pkgver.tar.gz::\$url/archive/refs/tags/v\$pkgver.tar.gz\")|" \
  -e "s/^sha256sums=.*/sha256sums=('$sha256')/" \
  -e '/^pkgver() {$/,/^}$/d' \
  -e 's/^  cd "\$pkgname"$/  cd "$pkgname-$pkgver"/' |
  cat -s)

# A reworded PKGBUILD line would slip past sed unnoticed, so check every edit landed.
for line in \
  "pkgname=crux-shell" \
  "pkgver=$version" \
  "conflicts=('crux-shell-git')" \
  "source=(\"\$pkgname-\$pkgver.tar.gz::\$url/archive/refs/tags/v\$pkgver.tar.gz\")" \
  "sha256sums=('$sha256')" \
  '  cd "$pkgname-$pkgver"'; do
  if ! grep -qxF -- "$line" <<<"$out"; then
    echo "stable-pkgbuild.sh: expected line missing: $line" >&2
    exit 1
  fi
done
if grep -qE "^pkgver\(\)|^provides=|git\+https" <<<"$out"; then
  echo "stable-pkgbuild.sh: crux-shell-git lines left over" >&2
  exit 1
fi

printf '%s\n' "$out"
