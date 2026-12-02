{ config, inputs, ... }:

let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.ax-bee = inputs.nixpkgs-stable.lib.nixosSystem {
    modules = with modules.nixos; [
      # -- foundation --
      agenix
      core-settings
      core-cli-tools
      home-manager

      # -- role --
      audio
      mango
      workstation

      # -- features --
      # adb
      emacs
      syncthing
      clamav
      # distrobox
      keyd
      openssh
      printing
      virtman
      wireguard
      zfs

      firefox
      # gaming
      mu4e
      restic

      # -- host --
      ax-bee
      {
        # Only Home Manager modules without a NixOS half go here. The features
        # above add their own Home Manager half via home-manager.sharedModules
        # (e.g. core-cli-tools brings fish, git, tmux; workstation brings emacs, gtk, ...).
        home-manager.users.ax.imports = with modules.homeManager; [
          strawberry
          # rust
          gleam
        ];
      }
    ];
  };

  flake.modules.nixos.ax-bee = {
    imports = [
      ./_hardware-configuration.nix
    ];

    # TODO: use stable's PGTK build once it ships Emacs 31.1 or newer.
    # Emacs 31.1 fixes the save-place TRAMP error, and PGTK provides native Wayland support.
    nixpkgs.overlays = [
      (final: prev: {
        emacs = inputs.nixpkgs-unstable.legacyPackages.${prev.stdenv.hostPlatform.system}.emacs31-pgtk;
      })
    ];

    boot.initrd.luks.devices."luks-1101d87b-2380-4455-a516-1dda026f32e3".device =
      "/dev/disk/by-uuid/1101d87b-2380-4455-a516-1dda026f32e3";
    networking.hostName = "ax-bee";
    networking.networkmanager.wifi.powersave = false;

    networking.hostId = "315ecd42"; # generated via `head -c4 /dev/urandom | od -A none -t x4`

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "25.05"; # Did you read the comment?
  };
}
