{ config, ... }:

{
  flake.modules.nixos.screen-lock = { pkgs, ... }: {
    home-manager.sharedModules = [ config.flake.modules.homeManager.screen-lock ];

    environment.systemPackages = with pkgs; [
      swayidle
      wlopm
    ];
  };

  flake.modules.homeManager.screen-lock = { pkgs, ... }: {
    home.packages = [ pkgs.swaylock ];
  };
}
