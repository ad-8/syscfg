# One Big Beautiful Repository

## I. dotfiles
NixOS hosts stow nothing. Their configs come from `nixos-config/`: Home
Manager on ax-bee and ax-t14, `/etc` on ax-fuji. Edit them there and
rebuild; the fish, mango and tmux configs are tangled there too.
Two exceptions:
- doom is a live link to `doom/`: Home Manager on ax-bee and ax-t14, a
  tmpfiles rule on ax-fuji.
- csm stays stowed until its config moves into the script. NixOS hosts have
  no stow, so use `nix run nixpkgs#stow -- -D --target=$HOME csm` there.

`dotfiles/` is for non-NixOS machines. From the root dotfiles folder:  
`stow -vR --target=$HOME *` or `stow -vR --target=$HOME mango/`  
To remove all:  
`stow -D --target=$HOME *`  
doom sits at the repo root (all stow machines, FreeBSD and OpenBSD too): from `~/syscfg`, `stow -vR --target=$HOME doom`

### After setting up a new machine (stow or rebuild)
Run the theme switcher once to create the per-app `active-theme.*` symlinks that the configs include/source:

```sh
bb ~/syscfg/scripts/bb/switch_theme.clj <theme-name>
```

Replace `<theme-name>` with a concrete value, like `nord`. On NixOS, start
waybar afterwards with `~/syscfg/scripts/waybar.clj launch`: it doesn't start
without its `active-theme.css`.

Run the switcher again after pulling theme changes, and after editing
`dotfiles/wlr-which-key/.config/wlr-which-key/menu.yaml`. The menu updates
only when the switcher runs. The first run has to be from a terminal, since
`c t` and `c T` are bindings in that menu.

## II. scripts
Collection of maintained and long-forgotten scripts.

## III. themes
Per-app color palettes; picked up by the theme switcher (see above) to populate the `active-theme.*` symlinks.

## IV. nixos
Second time's the charm?

### Configuration layout

Each host's `nixos-config/modules/hosts/<host>/configuration.nix` selects its
modules. Other files in the same host directory can add settings to that host's
NixOS module. The host imports its local `_hardware-configuration.nix` explicitly.

Opt-in features live under `nixos-config/modules/features/`. A feature can
provide NixOS and Home Manager modules in the same `default.nix`. Hosts select
the NixOS half in their system module list and the Home Manager half in
`home-manager.users.ax.imports`. Services under `features/homelab/` are selected
individually, so multiple hosts can use any of them.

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

