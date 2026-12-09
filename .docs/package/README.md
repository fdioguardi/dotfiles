# dotfiles-system

A meta-package. Installing it:

- pulls in every package a machine needs, through its `depends`;
- copies the system files kept in `~/.config/system` to `/etc` and `/boot`.

It comes in three **profiles**: `desktop`, `laptop` and `wsl`.
Each machine gets only what it can use: no games or Spotify on WSL,
no AMD drivers on the laptop.

Pacman knows about it afterwards, so `pacman -Qi dotfiles-system` tells
which profile is installed, `pacman -Qo /etc/wsl.conf` tells where a file comes
from, and `pacman -R dotfiles-system` takes the files out.

## Table of contents

- [Quick start](#quick-start)
- [Profiles](#profiles)
- [What each profile installs](#what-each-profile-installs)
- [Files it can't install](#files-it-cant-install)
- [Usage](#usage)
- [How it works](#how-it-works)
- [Changing it](#changing-it)
- [WSL notes](#wsl-notes)
- [Troubleshooting](#troubleshooting)
- [Limits](#limits)

## Quick start

On a machine that already has [paru](https://aur.archlinux.org/packages/paru-bin)
(`../install-packages.sh` installs it) and the dotfiles checked out:

```bash
cd ~/.docs/package
PROFILE=desktop paru -Bi .      # or laptop, or wsl
```

Then follow [Files it can't install](#files-it-cant-install),
and the profile's own notes.

If `PROFILE` is left out, it's detected:
`wsl` if `/proc/version` mentions Microsoft,
`laptop` if the machine has a battery, `desktop` otherwise.
Set it explicitly the first time anyway: a wrong guess means a lot of
packages you didn't want.

## Profiles

<!-- markdownlint-disable MD013 -->

| | desktop | laptop | wsl |
| --- | :---: | :---: | :---: |
| Shell, development and command line tools (`_core`) | yes | yes | yes |
| Graphical environment, audio, media, chat, browsers (`_workstation`) | yes | yes | no |
| Boot, kernel, firmware, Bluetooth, sensors | yes | yes | no |
| AMD graphics, LVM, `linux-lts`, Steam (`_desktop`) | yes | no | no |
| Intel graphics (`_laptop`) | no | yes | no |
| systemd-boot entries and initramfs config | yes | no | no |
| Touchpad options | no | yes | no |
| `wsl.conf` (systemd, default user) | no | no | yes |

Desktop and laptop share the `_workstation` list, so a change there reaches
both. The profile only decides which lists are added on top of `_core`.

<!-- markdownlint-enable MD013 -->

Both lists are arrays at the top of the [`PKGBUILD`](./PKGBUILD).

## What each profile installs

The names are the ones in [`PACKAGES.md`](../PACKAGES.md), which also explains
how to set each program up.

<!-- markdownlint-disable MD013 -->

### `_core`, in every profile

| Area | Packages |
| --- | --- |
| Shell | `dash`, `zsh`, `zsh-fast-syntax-highlighting` |
| Package management | `base-devel`, `git`, `paru-bin`, `informant`, `reflector`, `rsync`, `topgrade`, `downgrade`, `wget`, `archlinux-contrib` |
| Development | `claude-code`, `jdk-openjdk`, `jdk17-openjdk`, `jdk8-openjdk`, `rustup`, `cargo-update`, `bun-bin`, `typescript-language-server` |
| Containers | `docker`, `docker-compose`, `kubectl` |
| Neovim | `neovim`, `xclip`, `nodejs`, `ripgrep`, `fd`, `tree-sitter-cli`, `luarocks` |
| Language servers | `bash-language-server`, `jdtls`, `lua-language-server`, `pyright`, `ruff`, `rust-analyzer`, `taplo-cli` |
| Linters and formatters | `codespell`, `google-java-format`, `jq`, `markdownlint-cli`, `prettier`, `shellcheck-bin`, `shfmt`, `stylua`, `typos` |
| Files and utilities | `fzf`, `trash-cli`, `zip`, `unzip`, `rar`, `bc`, `git-delta`, `man-db`, `man-pages`, `tokei`, `tree`, `htop`, `ncdu` |
| Network | `ngrok`, `openssh`, `ssh-audit` |

Files: the two pacman hooks (`dashupdate.hook`, `mirrorupgrade.hook`) and
`sudoers.d/50-users`.

### `_workstation`, desktop and laptop

| Area | Packages |
| --- | --- |
| Boot and kernel | `base`, `linux`, `linux-headers`, `linux-firmware`, `mkinitcpio-firmware`, `intel-ucode` |
| Graphical environment | `xorg-server`, `xorg-xinit`, `lightdm`, `lightdm-mini-greeter`, `numlockx`, `accountsservice`, `bspwm-git`, `sxhkd`, `xorg-xrandr`, `xorg-xsetroot`, `polybar`, `eww-git`, `xorg-xinput`, `xdotool`, `xkb-switch`, `noto-fonts`, `xss-lock`, `dmenu` |
| Graphics | `mesa` |
| Terminal and office | `kitty`, `libreoffice-still`, `ttf-vista-fonts`, `ttf-ms-fonts` |
| Audio | `pipewire`, `pipewire-pulse`, `wireplumber`, `playerctl`, `pulsemixer`, `ncspot` |
| Bluetooth | `bluez`, `bluez-utils`, `bluetui` |
| Chat | `discord`, `slack-desktop`, `telegram-desktop` |
| Network | `networkmanager`, `firefox`, `chromium` |
| Files | `thunar`, `xarchiver`, `thunar-archive-plugin`, `sshfs`, `gvfs`, `gvfs-smb` |
| Media | `feh`, `mpv`, `yt-dlp`, `mpv-mpris`, `mpv-thumbfast-git`, `mpv-modernz-git`, `qbittorrent`, `stremio`, `calibre`, `catt`, `mkchromecast-git`, `zathura`, `zathura-pdf-mupdf` |
| Utilities | `maim`, `simplescreenrecorder`, `unclutter`, `jetbrains-toolbox`, `minikube` |
| Hardware | `lm_sensors`, `xsensors`, `smartmontools` |

Files: `vconsole.conf`, the X keyboard and monitor-timeout configs,
the LightDM drop-in, the `logind` and `sleep` idle settings,
and the two `sshd` drop-ins.

### `_desktop`

`linux-lts`, `lvm2`, `xf86-video-amdgpu`, `vulkan-radeon`, `lib32-mesa`,
`lib32-vulkan-radeon`, `steam`.

Files: the mkinitcpio config (`amdgpu` and `lvm2` in the initramfs)
and the systemd-boot entries.

### `_laptop`

`vulkan-intel`. It's a guess based on the old Intel laptop: change it when you
know the real hardware. It's written in `PACKAGES.md` as a comment, so the
desktop doesn't install it.

Files: the touchpad options (`Tapping`, `NaturalScrolling`).

The laptop has no boot files on purpose: the entries hold the UUID of that
machine's disk, so write them when you install it, based on the desktop's
under `~/.config/system/boot/`.

### `wsl`

Only `_core`, plus `/etc/wsl.conf`:

```ini
[boot]
systemd=true

[user]
default=fdioguardi
```

The default user is the one WSL logs in as. Without it, installing the
package would leave the distribution starting as root.

Nothing that Windows already does: no desktop, no browser, no audio, no
Bluetooth, no Spotify (`ncspot`), no Steam, no screen recorder.

## Files it can't install

A package can't contain a file another package owns: pacman refuses
(`exists in filesystem`). These files are kept in `~/.config/system`
anyway, as the reference, and have to be copied by hand:

| File | Owned by | Why it's kept |
| --- | --- | --- |
| `etc/pacman.conf` | `pacman` | sandbox and repository options |
| `etc/pam.d/sshd` | `openssh` | password plus a one-time code, in this order |
| `etc/bluetooth/main.conf` | `bluez` | `Experimental` and `KernelExperimental` |
| `etc/xdg/reflector/reflector.conf` | `reflector` | mirror selection |
| `etc/lightdm/Xsession` | `lightdm` | `#!/bin/bash` instead of `sh` |
| `etc/lightdm/lightdm-mini-greeter.conf` | `lightdm-mini-greeter` | greeter look |

<!-- markdownlint-enable MD013 -->

They're copied like this:

```bash
sudo install -Dm644 ~/.config/system/etc/pacman.conf /etc/pacman.conf
```

`install -Dm644 SOURCE DEST` copies the file, creates the missing folders
(`-D`) and leaves it readable by everyone and writable only by root (`-m644`).
Pacman will leave a `.pacnew` next to them when the owning package changes
its own copy: compare them with `diff` and merge by hand.

On WSL only `pacman.conf` and `reflector.conf` matter.

## Usage

### Install

```bash
cd ~/.docs/package
PROFILE=desktop paru -Bi .
```

`paru -B` builds the `PKGBUILD` in the given directory, `-i` installs the
result. Paru is used, not `makepkg -si`, because `makepkg` can only fetch
dependencies from the official repositories, and many of these come from the
AUR (`bspwm-git`, `eww-git`, `claude-code`...).

The first time on a machine that already has some of these files, pacman stops
with `exists in filesystem`, because it doesn't own them yet. Let it take them:

```bash
PROFILE=desktop paru -Bi . --overwrite '/etc/*' --overwrite '/boot/*'
```

Only do it if the files in `~/.config/system` are the ones you want:
the ones on the machine are overwritten, with no copy.

### Check what it will do

```bash
PROFILE=wsl makepkg --printsrcinfo        # name, version, depends
PROFILE=wsl makepkg -f --nodeps           # builds it without installing
pacman -Qip dotfiles-system-*.pkg.tar.zst # metadata and dependencies
pacman -Qlp dotfiles-system-*.pkg.tar.zst # files it would install
```

`--nodeps` skips the dependency check, which is fine just to look at the
result. The `.pkg.tar.zst`, `src/` and `pkg/` are ignored by the folder's
`.gitignore`.

### Update

```bash
cd ~/.docs/package
PROFILE=desktop paru -Bi .
```

The version is the number of commits in the dotfiles repository,
so every new commit is a new version, and it reinstalls the files
and dependencies. Files that you edited in `/etc` are kept and the new ones
come as `.pacnew`.

### Change the profile

Install again with the other profile:

```bash
PROFILE=laptop paru -Bi .
```

The package has one name, so it replaces the old one: its dependencies change
and its files too. Packages only the old profile needed stay installed, but
pacman marks them as dependencies that nothing needs anymore, so
`pacman -Qdtq` lists them: remove what you don't want with `pacman -Rns`.

### Remove

```bash
sudo pacman -Rns dotfiles-system
```

It removes the files it installed, and the dependencies that were installed
only because of it and that nothing else needs (`-s`). For a profile like
`desktop` that is a long list: read it before accepting, or use `-R` to remove
only the meta-package. Packages you installed yourself first are kept.

## How it works

A `PKGBUILD` is a bash script that `makepkg` reads. It sets variables
(`pkgname`, `depends`...) and defines functions. This one:

1. **Picks the profile.** `PROFILE` from the environment, or
   `_detect_profile`. Anything but `desktop`, `laptop` or `wsl` stops the build.
2. **Builds `depends`.** `_core`, plus `_workstation` for desktop and laptop,
   plus the list of the profile itself (`_desktop`, `_laptop`, `_wsl`). The
   last step uses an *indirect expansion* (`${!name}`) to read the array
   whose name was built from the profile. Duplicates are removed because
   `makepkg` refuses them.
3. **Builds the file list**, the same way (`_files_core`...).
4. **Sets the version** from the number of commits in the dotfiles repository
   (`git rev-list --count HEAD`), with `1` as the fallback if it can't be read.
5. **`package()`** copies each file from `~/.config/system` to `$pkgdir`,
   an empty directory that is the future `/` of the package. Files under
   `etc/sudoers.d/` get mode 440, since `sudo` ignores a file with other
   permissions; the rest, 644.
6. **`backup`** lists every file under `/etc`: if you edit one by hand,
   pacman doesn't overwrite it on the next update and writes the new one as
   `.pacnew`.
7. **`dotfiles-system.install`** only prints a reminder after installing.
   Packages shouldn't enable services or rebuild things behind your back.

The package is `arch=(any)`: it holds text files only, nothing is compiled.
There's no `source`, because the files are already on disk. Set `SYSTEM_DIR`
to read them from somewhere else.

[`check.sh`](./check.sh) compares the package lists with
`PACKAGES.md`, because the same package names live in two places:
the `PKGBUILD` decides what gets installed,
and `PACKAGES.md` is what `install-packages.sh` reads and what documents
each program. It runs `makepkg --printsrcinfo` for the three profiles
and prints what's in only one of them.

## Changing it

**Add a package.** Put it in `PACKAGES.md` (with its setup notes) and in the
right list of the `PKGBUILD`. Then:

```bash
./check.sh
```

If a package is for one kind of machine only, write it in `PACKAGES.md` as a
comment, like `vulkan-intel`, so `install-packages.sh` skips it and `check.sh`
still sees it.

**Add a system file.** Copy it to `~/.config/system`, keeping its path, and add
that path to the right `_files_*` array. First check who owns the file on the
machine:

```bash
pacman -Qo /etc/some/file
```

If a package owns it, don't add it to the arrays: add it to the table in
[Files it can't install](#files-it-cant-install). Better, see whether the
program reads drop-ins (`something.conf.d/`), and keep only your lines in
one of those.

**Add a profile.** Make a `_name` array, a `_files_name` array, and a `case`
branch if it doesn't share `_workstation`.

## WSL notes

- Install the `wsl` profile from inside the distribution: `PROFILE=wsl`.
  Check the detection with `grep -i microsoft /proc/version`.
- `wsl.conf` turns on systemd (needed by `docker` and by the `reflector`
  hook). Restart the distribution afterwards, from Windows:
  `wsl --shutdown`.
- The kernel, bootloader and firmware come from Windows. That's why `base`,
  `linux` and `intel-ucode` aren't in this profile.
- `xclip` is there for Neovim's clipboard. It works through WSLg on
  Windows 11.
- `docker` runs its daemon inside the distribution. If you prefer Docker
  Desktop, remove `docker` from `_core` for this profile.
- Not in the profile, but useful at work: `wslu` (from the AUR) has
  `wslview`, to open links in the Windows browser. Add it to `_wsl` if you
  want it.
- Windows paths in `PATH` slow down the shell completion. If it bothers you,
  add `[interop]` with `appendWindowsPath=false` to `wsl.conf`, and then
  Windows programs need their full path.

## Troubleshooting

**`exists in filesystem`**: see [Install](#install), `--overwrite`.

**`target not found`** or a missing AUR package: it was renamed or removed.
Search it with `paru -Ss name`, then fix it in the `PKGBUILD` and in
`PACKAGES.md`, and run `./check.sh`.

**`PROFILE must be desktop, laptop or wsl`**: a typo in `PROFILE`.

**`Missing .../etc/...`** while building: a path in a `_files_*` array has no
file in `~/.config/system`.

**`unable to satisfy dependency`** with `makepkg -s`: use `paru -Bi .`.

**`sudo` says `bad permissions`**: the file in `/etc/sudoers.d/` must be mode
0440. The package does it right; one that was copied by hand may not be.

## Limits

- The package lists are chosen by hand. A new program installed with
  `pacman -S` isn't in any profile until you add it.
- Packages are installed from the repositories at their current version.
  There is no lock file.
- `vulkan-intel` and the laptop's lack of boot files are assumptions about a
  machine that isn't here: review them when you install it.
- The `sshd` drop-ins come with the workstation profiles, but `sshd` stays
  off, and its 2FA needs `pam.d/sshd` (a file you copy by hand) and the
  `libpam-google-authenticator` package. See `PACKAGES.md` before enabling it.
- Services aren't enabled by the package. After installing, enable what the
  profile needs: `NetworkManager`, `bluetooth`, `lightdm` (desktop and laptop),
  `reflector.timer`, `docker`.
