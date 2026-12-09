# One Big Beautiful Repository

## Repository layout

- `nixos-config/` - NixOS flake for my workstation, laptop, server, and a VM template
- `freebsd/` - dotfiles and scripts for FreeBSD 
- `openbsd/` - dotfiles and scripts for OpenBSD  
- `dotfiles/` - legacy dotfiles, general purpose
- `doom/` - shared Doom Emacs config
- `scripts/` - general scripts
- `themes/` - per-app color palettes

## NixOS

To inspect a host's enabled services and programs, its packages and which file
adds each one, see [`nixos-config/REPL.md`](nixos-config/REPL.md).

### Installation with LUKS -> convert to flake-based config

Boot the `Graphical ISO image` and connect to WiFi in the live session's
GNOME menu: the installer downloads packages. In the installer (Calamares),
turn on encryption, create the user `ax` and choose `No desktop`; the flake
brings the desktop.

Post-install steps (the fresh system has bash, not fish; `$` = run as `ax`,
not root; `sudo` where root is needed):

1. Log in on the TTY as `ax` (not root), switch to the German layout (step 4
   sets it for good) and connect to WiFi (will be saved for later).
```bash
$ sudo loadkeys de-latin1
$ nmcli device wifi connect 'SSID' --ask
```

2. Open a shell with git and vim; run steps 2-4 inside it:
```bash
$ nix-shell -p git vim
```
   Then clone the `syscfg` repo and copy the new hardware config:
```bash
$ git clone https://github.com/ad-8/syscfg.git ~/syscfg
$ cp /etc/nixos/hardware-configuration.nix ~/syscfg/nixos-config/modules/hosts/<host>/_hardware-configuration.nix
```
   For a *new* host, create its folder first (see "New host" below). The
   flake only sees files git tracks, so add the new directory before step 4:
```bash
$ git -C ~/syscfg add nixos-config/modules/hosts/<host>
```

3. Open `~/syscfg/nixos-config/modules/hosts/<host>/configuration.nix` in vim
   and delete the old `boot.initrd.luks.devices` statement (the old install's
   or the template's swap). Always: a leftover makes the boot wait for a
   device that doesn't exist. With LUKS swap, first put the cursor above it
   and read in the installer's line:
```vim
:r !grep 'luks.devices' /etc/nixos/configuration.nix
```

4. In the same shell, build the flake config for the next boot and reboot.
   On a host with agenix secrets the first boot reports decrypt errors, because
   the new host key isn't a recipient yet; that's expected. Do the rekey
   *after* this reboot, see "Hosts with agenix secrets" below.
```bash
$ sudo env NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild boot --flake ~/syscfg/nixos-config#<host>
$ sudo reboot
```

5. follow the ~5 post-setup steps in `~/org/nixos.org` (run the theme switcher, set up doom emacs and firefox, ...)

#### New host

A new machine needs its own folder under `nixos-config/modules/hosts/`; the
flake picks up every folder there by itself, nothing else lists hosts. In
step 2, after the clone, copy an existing host as a template instead of
copying only the hardware config, and generate a ZFS host ID:
```bash
$ cd ~/syscfg/nixos-config/modules/hosts
$ cp -r ax-t14 <host>
$ sed -i 's/ax-t14/<host>/g' <host>/configuration.nix
$ cp /etc/nixos/hardware-configuration.nix <host>/_hardware-configuration.nix
$ head -c4 /dev/urandom | od -A none -t x4 | tr -d ' '
```
Then edit `<host>/configuration.nix`:
- the module list: the roles and features this machine gets (the template's
  is a laptop setup);
- `networking.hostId`: the value the last command printed;
- `system.stateVersion` and `home-manager.users.ax.home.stateVersion`: the
  current release;
- drop laptop-only settings (power button, upower) on a desktop or server;
- if the host gets agenix secrets: add `openssh` to the module list (agenix
  decrypts with the SSH host key, which only sshd creates).

Continue with the `git add` in step 2, then step 3 (the template's old swap
line goes). Afterwards commit and push the new folder from the host (needs
`~/.ssh` and the SSH remote, see below) or from another machine.

#### Reinstalling an existing host

- Before wiping: back up `~/.ssh`, push any unpushed work. Syncthing gets
  paired fresh (new device ID).
- After step 4, in this order: restore `~/.ssh`,
  switch the remote to SSH, then commit and push the host's new
  `_hardware-configuration.nix` and `configuration.nix` (after the agenix
  steps below, if the host has secrets):
```fish
git -C ~/syscfg remote set-url origin git@github.com:ad-8/syscfg.git
```
- Keep the host's `system.stateVersion`; a fresh disk may also take the
  current release. Keep the shared `home.stateVersion` in
  `nixos-config/modules/base/home-manager.nix` as it is: changing it changes
  every host. A host with a fresh (not restored) home may set its own in
  `nixos-config/modules/hosts/<host>/configuration.nix`:
```nix
system.stateVersion = "26.11";
home-manager.users.ax.home.stateVersion = "26.11";
```

#### Hosts with agenix secrets

A fresh install has a new SSH host key, so the host's secrets don't decrypt
until that key is a recipient. Check `agenix-rules.nix` to see which hosts
this applies to. The rekey needs the `ax` editor key (`ax@ax-bee`): on ax-bee
it is the `ax@ax-bee` key in the restored `~/.ssh`; anywhere else, copy it from KeePass
into a RAM-only file such as `/run/user/(id -u)/ax-agenix-key` (`chmod 600`)
and `shred -u` it afterwards.

1. Replace the host's old key (e.g. `ax-bee = "ssh-ed25519 …"`) in
   `nixos-config/secrets/agenix-rules.nix` with the new
   `/etc/ssh/ssh_host_ed25519_key.pub`; leave the `ax` user key alone. A new
   host has no old key: add its key as a new entry and to the `publicKeys` of
   the secrets it needs.

2. Rekey from inside `secrets/` (agenix finds `agenix-rules.nix` there; it
   isn't installed as a command) and rebuild; then commit and push the rules
   file, the rekeyed `.age` files and the hardware files:
```fish
cd ~/syscfg/nixos-config/secrets
nix run github:ryantm/agenix -- --rekey -i <ax-key>
sudo nixos-rebuild switch --flake ~/syscfg/nixos-config#<host>
```

## Legacy Dotfiles

Run Stow from the directory that contains the package you want.

- General configs live in `~/syscfg/dotfiles`.
- FreeBSD configs live in `~/syscfg/freebsd/dotfiles`.
- OpenBSD configs live in `~/syscfg/openbsd/dotfiles`.
- For Doom on a stow-based machine, run `stow -vR --target=$HOME doom` from `~/syscfg`.

To restow every general package, run:

```fish
cd ~/syscfg/dotfiles
stow -vR --target=$HOME *
```

To remove all those links, run from the same directory:

```fish
stow -D --target=$HOME *
```

For example, restow tmux on FreeBSD with:

```sh
cd ~/syscfg/freebsd/dotfiles
stow -vR --target="$HOME" tmux
```

Remove its links from the same directory with:

```sh
stow -D --target="$HOME" tmux
```

On NixOS, use the flake for dotfiles. For the separate `csm` config, run
`nix run nixpkgs#stow -- -R --target=$HOME csm` from `~/syscfg/dotfiles`.
Use `-D` in place of `-R` to remove the links.

## Themes

Run the switcher once from a terminal to create the theme links. Replace
`nord` with the theme you want.

On Linux:

```sh
bb ~/syscfg/scripts/bb/switch_theme.clj nord
```

On FreeBSD:

```sh
~/syscfg/freebsd/scripts/switch_theme.sh nord
```

On NixOS desktops, start Waybar after the first run with
`~/syscfg/scripts/waybar.clj launch`. It needs `active-theme.css`.
Run the switcher again after pulling theme changes.

On Linux, edit `dotfiles/wlr-which-key/.config/wlr-which-key/menu.yaml`, then
rerun the theme switcher to regenerate `~/.config/wlr-which-key/config.yaml`.
