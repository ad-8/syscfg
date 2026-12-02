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

Choose `GNOME` when booting the `Graphical ISO image` (uses the Calamares installer) *and* choose `GNOME` instead of `No desktop` in the installer for an easy initial WiFi setup.

Post-install steps:  
1. Add this line to `/etc/nixos/configuration.nix`:
```nix
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

Also add `git` and `vim` to `environment.systemPackages` for the next steps.

2. `sudo nixos-rebuild switch`

3. `git clone https://github.com/ad-8/syscfg`

4. `cp /etc/nixos/hardware-configuration.nix ~/syscfg/nixos-config/modules/hosts/<host>/_hardware-configuration.nix`

5. if *not* using LUKS, skip this step  
   add this line from `/etc/nixos/configuration.nix` to `~/syscfg/nixos-config/modules/hosts/<host>/configuration.nix`  
   (or replace existing equivalent)
```nix
   boot.initrd.luks.devices... = "/dev/disk/by-uuid/..."
```

6. `sudo nixos-rebuild boot --flake ~/syscfg/nixos-config#<host>` and reboot

7. follow the ~5 post-setup steps in `~/org/nixos.org` (run the theme switcher, set up doom emacs and firefox, ...)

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
