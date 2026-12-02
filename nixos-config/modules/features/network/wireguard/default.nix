{ config, ... }:

{
  flake.modules.nixos.wireguard = {
    home-manager.sharedModules = [ config.flake.modules.homeManager.wireguard ];

    # https://wiki.nixos.org/wiki/WireGuard#wg-quick_issues_with_NetworkManager
    # didn't have this problem, but for me,
    # prevents DNS leaks and works well with `wg-quick up`
    networking.networkmanager.dns = "systemd-resolved";
    services.resolved.enable = true;

    security.sudo.extraRules = [
      {
        users = [ "ax" ];
        commands = [
          {
            # TODO apparently installing wg-quick as *system* pkg and using that path is more stable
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
