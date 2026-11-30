{ config, inputs, ... }:

let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.ax-fuji = inputs.nixpkgs-stable.lib.nixosSystem {
    modules = with modules.nixos; [
      # foundation
      agenix
      core
      babashka
      home-manager

      # homelab
      audiobookshelf
      forgejo
      gatus-push
      homepage
      jellyfin
      navidrome
      radicale
      searx

      # features
      emacs
      syncthing
      openssh
      podman
      restic

      # host
      ax-fuji
      {
        home-manager.users.ax = { lib, ... }: {
          imports = with modules.homeManager; [
            btop
            doom
            fastfetch
            fish
            git
            starship
            tmux
            vim
          ];
          programs.starship.enableBashIntegration = lib.mkForce true;
        };
      }
    ];
  };

  flake.modules.nixos.ax-fuji =
    { pkgs, ... }:
    {
      imports = [
        ./_hardware-configuration.nix
      ];

      boot.initrd.luks.devices."luks-2fc19056-a600-4e50-8de6-47b442b623c9".device =
        "/dev/disk/by-uuid/2fc19056-a600-4e50-8de6-47b442b623c9";

      networking.hostName = "ax-fuji";

      environment.systemPackages = with pkgs; [
        vlock
        yt-dlp
      ];

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-compute-runtime-legacy1
        ];
      };

      networking.firewall = {
        enable = true;
        allowedTCPPorts = [
          2283 # immich
          3388 # TODOmacs
          9090 # linkding
        ];
        allowedUDPPorts = [ ];
      };

      system.stateVersion = "25.05";
    };
}
