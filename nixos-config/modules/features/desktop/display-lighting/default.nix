{ config, ... }:

let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.display-lighting = { config, pkgs, ... }: {
    home-manager.sharedModules = [ modules.homeManager.display-lighting ];

    # https://wiki.nixos.org/wiki/Backlight
    hardware.i2c.enable = true;
    users.users.ax.extraGroups = [ config.hardware.i2c.group ];

    # Brillo replaces light, which was removed from Nixpkgs in 26.05.
    hardware.brillo.enable = true;

    environment.systemPackages = [ pkgs.gammastep ];
  };

  flake.modules.homeManager.display-lighting = { pkgs, ... }: {
    home.packages = [ pkgs.ddcutil ];
  };
}
