# Installation

## WSL, in one step

From Windows, install the distribution and open it (it starts as root):

```powershell
wsl --install archlinux
```

Then, as root:

```bash
curl -fsSL https://raw.githubusercontent.com/fdioguardi/dotfiles/master/.docs/bootstrap-wsl.sh | bash
```

[The script](./bootstrap-wsl.sh) creates the user (`fdioguardi`, change it with
`USERNAME=name bash`) in `wheel` with zsh, sets `/etc/wsl.conf` (systemd and
default user), clones these dotfiles, installs `paru-bin` and the
[meta-package](./package/README.md) with the `wsl` profile.
Restart the distribution from Windows (`wsl --terminate archlinux`),
and do what's left: [After cloning](#after-cloning) and the
[WSL notes](./package/README.md#wsl-notes).

A root password isn't needed on WSL: `wsl -u root` opens a root shell.

The rest of this file is the manual way, for any machine.

## Bare repository

This is a git bare repository, which means it's been created without a working tree.
It takes a few more steps than usual to get it running.

## How to clone

Fetch the repository:

```bash
alias d='/usr/bin/git --git-dir="$HOME"/.local/share/dotfiles --work-tree="$HOME"'
git clone --bare "https://www.github.com/fdioguardi/dotfiles" "$HOME/.local/share/dotfiles"
d checkout
d config --local status.showUntrackedFiles no
```

1. Define an alias to work with the git bare repository.

2. Clone the repository itself into `$HOME/.local/share/dotfiles`.
   The name of this folder is unimportant,
   as long as it's consistent with the name given in the first command.

3. Fetch remote files.
   This command will fail if there are any local files with identical
   names to the ones in the repository.
   Back up and remove those files, then execute this command again.

4. Prevent untracked files from showing when running `d status`.

## After cloning

The repository was cloned using HTTPS, and commits can't be made yet:
git signs every commit with the machine's SSH key, which doesn't exist.
Create it (`ssh-keygen` comes from `openssh`):

```bash
ssh-keygen -t ed25519 -C "$USER@$(cat /etc/hostname 2> /dev/null || echo wsl)"
cat ~/.ssh/id_ed25519.pub
```

Add the public key to:

- GitHub, twice: as an *Authentication Key* (to push)
  and as a *Signing Key* (so commits show as "Verified").
- The work GitLab, as a normal SSH key (to push).

The work GitLab (`gitlab.colescba.org.ar`, later `git.colescba.org.ar`)
is v11, which can't verify SSH signatures, so `~/.config/git/work`
signs with GPG there, and sets the work email.
Create the GPG key in a real terminal (gpg needs one for the passphrase):

```bash
gpg --quick-gen-key "Felipe Dioguardi <felipe.dioguardi@colescba.org.ar>" rsa4096 sign never
gpg --armor --export felipe.dioguardi@colescba.org.ar
```

and paste the public key in GitLab, under *Settings → GPG Keys*.

Check it works and point the repository to SSH:

```bash
ssh -T git@github.com
d remote set-url origin git@github.com:fdioguardi/dotfiles.git
```

## Dependencies

This dotfiles require [many packages](./PACKAGES.md) to work properly.
They can be installed by running [this script](./install-packages.sh):
`"$HOME"/.docs/install-packages.sh`,
which downloads an AUR helper and uses it to get everything else.

A [meta-package](./package/README.md) does the same per machine
(desktop, laptop or WSL), and also installs the system files.

## Colors

The color scheme of kitty, zathura, eww, polybar and bspwm comes from
`~/.config/colorschemes`. The generated files aren't tracked,
so create them once after cloning:

```bash
recolorize ayu
```

## System files

`~/.config/system/` mirrors files that live outside of `$HOME`,
under `/etc` and `/boot`. They aren't linked, copy them by hand:

```bash
sudo install -Dm644 ~/.config/system/etc/vconsole.conf /etc/vconsole.conf
```

Some of them need an extra step:

- `etc/mkinitcpio.conf.d/watermelon.conf` loads `amdgpu` and `lvm2`
  in the initramfs. Rebuild it with `sudo mkinitcpio -P`.
- `boot/loader/` holds the systemd-boot entries, with `linux-lts` as a fallback.
  The microcode is loaded by mkinitcpio's `microcode` hook.
- `etc/systemd/logind.conf.d/idle.conf` and `etc/systemd/sleep.conf.d/idle.conf`
  suspend the PC when idle, and hibernate it later.
  This needs the swap volume in `resume=`.
- `etc/lightdm/` logs in automatically into bspwm, with the mini greeter.
- `etc/pacman.d/hooks/` keeps `dash` as `/bin/sh`
  and refreshes the mirrors after `pacman-mirrorlist` updates.
