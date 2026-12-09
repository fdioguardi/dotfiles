#!/bin/bash

# Set up a fresh Arch Linux WSL distribution with these dotfiles.
# Run it as root, right after `wsl --install archlinux`:
#
#   curl -fsSL https://raw.githubusercontent.com/fdioguardi/dotfiles/master/.docs/bootstrap-wsl.sh | bash
#
# Or, to pick another user name: ... | USERNAME=felipe bash
#
# Then restart the distribution from Windows (`wsl --terminate archlinux`)
# so that systemd and the default user take effect.

# Dependencies: pacman, a network connection
# Installs: sudo, git, base-devel, zsh, paru-bin, the dotfiles and the
# dotfiles-system meta-package with the wsl profile

set -euo pipefail

readonly USERNAME="${USERNAME:-fdioguardi}"
readonly REPO="https://github.com/fdioguardi/dotfiles"

[[ $EUID -eq 0 ]] || { echo "$0: run it as root" >&2; exit 1; }

# The keyring of a fresh image may be old
pacman-key --init
pacman -Sy --noconfirm --needed archlinux-keyring
pacman -Su --noconfirm --needed sudo git base-devel zsh

if ! id "$USERNAME" &> /dev/null; then
  useradd -m -G wheel -s /usr/bin/zsh "$USERNAME"
  echo "Password for $USERNAME:"
  passwd "$USERNAME" < /dev/tty
fi

# Temporary, removed at the end: the meta-package installs 50-users.
# Not the same name, or pacman would leave the package's as a .pacnew
install -Dm440 /dev/stdin /etc/sudoers.d/00-bootstrap <<< '%wheel ALL=(ALL:ALL) NOPASSWD: ALL'

# Log in as the user from now on (the meta-package's wsl.conf keeps this)
printf '[boot]\nsystemd=true\n\n[user]\ndefault=%s\n' "$USERNAME" > /etc/wsl.conf

# Everything else runs as the user, as makepkg refuses root
runuser -u "$USERNAME" -- bash -euo pipefail -s "$REPO" << 'USER'
cd "$HOME"
d() { git --git-dir="$HOME/.local/share/dotfiles" --work-tree="$HOME" "$@"; }

if [[ ! -d .local/share/dotfiles ]]; then
  git clone --bare "$1" .local/share/dotfiles
  # Files the distribution ships (.bashrc...) would block the checkout
  { d checkout 2>&1 || true; } | awk '/^\s+\./ {print $1}' \
    | xargs -r -I{} mv {} {}.orig
  d checkout
  d config --local status.showUntrackedFiles no
fi

if ! pacman -Q paru-bin &> /dev/null; then
  tmp=$(mktemp -d)
  git clone https://aur.archlinux.org/paru-bin.git "$tmp"
  (cd "$tmp" && makepkg -si --noconfirm)
  rm -rf "$tmp"
fi

# Files that belong to other packages (see package/README.md)
sudo install -Dm644 .config/system/etc/pacman.conf /etc/pacman.conf
sudo install -Dm644 .config/system/etc/xdg/reflector/reflector.conf \
  /etc/xdg/reflector/reflector.conf
sudo pacman -Syu --noconfirm
sudo rm -f /etc/pacman.conf.pacnew

# Some dependency needs cargo, and paru would pick rust as its provider,
# which conflicts with rustup
sudo pacman -S --noconfirm --needed rustup
rustup default stable

# paru -B ends with `git restore`, which fails because ~ has no .git:
# check the package itself instead of paru's exit code
cd .docs/package
PROFILE=wsl paru -Bi . --skipreview --noconfirm \
  --overwrite /etc/wsl.conf --overwrite '/etc/sudoers.d/*' || true
pacman -Q dotfiles-system
USER

rm -f /etc/sudoers.d/00-bootstrap

# Setup from PACKAGES.md. Services are only enabled: systemd starts
# after the restart
ln -sfT dash /usr/bin/sh
usermod -aG docker,informant "$USERNAME"
systemctl enable docker.service reflector.timer

cat << EOF

Done. From Windows, restart the distribution:

  wsl --terminate archlinux

Then, as $USERNAME, see "WSL" in ~/.docs/INSTALL.md for what's left
(the SSH key, to push and to sign commits).
EOF
