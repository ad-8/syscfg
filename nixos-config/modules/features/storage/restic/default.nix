{ config, ... }:

{
  flake.modules.homeManager.restic = {
    home.file.".restic-exclude".source = ./.restic-exclude;
  };

  flake.modules.nixos.restic =
    { pkgs, ... }:
    {
      home-manager.sharedModules = [ config.flake.modules.homeManager.restic ];

      environment.systemPackages = with pkgs; [
        restic
        rclone
      ];
    };
}
