{ config, ... }:

let
  modules = config.flake.modules;
in
{
  flake.modules.nixos.miniflux =
    { config, ... }:
    {
      imports = [ modules.nixos.agenix ];

      networking.firewall.allowedTCPPorts = [ 8089 ];

      age.secrets.miniflux-admin.file = ../../../../secrets/miniflux-admin.age;

      services.miniflux = {
        enable = true;
        adminCredentialsFile = config.age.secrets.miniflux-admin.path;
        config = {
          LISTEN_ADDR = "0.0.0.0:8089";
        };
      };
    };
}
