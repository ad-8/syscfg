{
  flake.modules.nixos.bluetooth = {
    hardware.bluetooth.enable = true;
    services.blueman.enable = true; # provides blueman-applet and blueman-manager
  };

  flake.modules.homeManager.bluetooth = { pkgs, ... }: {
    home.packages = [ pkgs.bluetui ];
  };
}
