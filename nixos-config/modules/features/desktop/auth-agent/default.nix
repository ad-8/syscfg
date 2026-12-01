{ config, ... }:

{
  flake.modules.nixos.auth-agent = {
    home-manager.sharedModules = [ config.flake.modules.homeManager.auth-agent ];

    security.polkit.enable = true;
  };

  flake.modules.homeManager.auth-agent =
    { pkgs, ... }:
    {
      # https://wiki.nixos.org/wiki/Polkit
      systemd.user.services.polkit-gnome-authentication-agent-1 = {
        Unit = {
          Description = "polkit-gnome-authentication-agent-1";
          Wants = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Install = {
          WantedBy = [ "graphical-session.target" ];
        };
        Service = {
          Type = "simple";
          ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
          Restart = "on-failure";
          RestartSec = 1;
          TimeoutStopSec = 10;
        };
      };
    };
}
