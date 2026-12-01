{ config, ... }:

{
  flake.modules.nixos.wireguard = {
    home-manager.sharedModules = [ config.flake.modules.homeManager.wireguard ];

    security.sudo.extraRules = [
      {
        users = [ "ax" ];
        commands = [
          {
            command = "/etc/profiles/per-user/ax/bin/wg-quick";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  flake.modules.homeManager.wireguard = { pkgs, ... }: {
    home.packages = [ pkgs.wireguard-tools ];
  };
}
