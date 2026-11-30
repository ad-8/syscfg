{ config, inputs, ... }:

let
  modules = config.flake.modules;
  mkBee = storage: inputs.nixpkgs-stable.lib.nixosSystem {
    modules = with modules.nixos; [
      # foundation
      agenix
      core
      babashka
      home-manager

      # role
      audio
      mango
      workstation

      # features
      adb
      emacs
      syncthing
      clamav
      distrobox
      keyd
      openssh
      printing
      virtman
      wireguard
      zfs

      firefox
      gaming
      mu4e
      restic

      # host
      ax-bee
      {
        home-manager.users.ax.imports = with modules.homeManager; [
          workstation
          audio
          mango
          gaming
          mu4e
          strawberry
          restic
          wireguard
          rust
          gleam
        ];
      }
    ] ++ storage;
  };
in
{
  flake.nixosConfigurations.ax-bee = mkBee [ ./_legacy-storage.nix ];
  flake.nixosConfigurations.ax-bee-disko = mkBee [
    inputs.disko.nixosModules.disko
    (import ../../base/_disk-layout.nix {
      device = "/dev/disk/by-id/nvme-eui.6479a79c1a303a26";
      encrypted = true;
      swapSize = "9G";
    })
    ../../base/_encrypted-swap-boot.nix
  ];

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
