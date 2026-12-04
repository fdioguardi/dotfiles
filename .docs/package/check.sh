#!/bin/bash

# Compare the packages of every profile in the PKGBUILD with the ones in
# ../PACKAGES.md, the list install-packages.sh reads. Run it after editing
# either, and fix whatever it prints.

# Dependencies: bash, makepkg
# Installs: nothing

set -e

cd "$(dirname "$0")"

readonly DOCS="../PACKAGES.md"

# Same parsing as install-packages.sh, but it also reads the commented lines,
# which is how PACKAGES.md lists what only some machines use
documented=$(grep -Eio '\(https://(aur\.)?archlinux\.org/packages[^)]+\)' "$DOCS" \
  | sed -E 's|/?\)$||; s|.*/||' | sort -u)

packaged=$(for profile in desktop laptop wsl; do
  PROFILE=$profile makepkg --printsrcinfo | awk '$1 == "depends" {print $3}'
done | sort -u)

only_docs=$(comm -23 <(echo "$documented") <(echo "$packaged"))
only_pkgbuild=$(comm -13 <(echo "$documented") <(echo "$packaged"))

status=0

if [[ -n $only_docs ]]; then
  echo "In PACKAGES.md but in no profile:"
  sed 's/^/  /' <<<"$only_docs"
  status=1
fi

if [[ -n $only_pkgbuild ]]; then
  echo "In a profile but not in PACKAGES.md:"
  sed 's/^/  /' <<<"$only_pkgbuild"
  status=1
fi

[[ $status -eq 0 ]] && echo "PACKAGES.md and the PKGBUILD agree."
exit "$status"
