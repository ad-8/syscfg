{ config, ... }:

{
  flake.modules.nixos.audio = {
    home-manager.sharedModules = [ config.flake.modules.homeManager.audio ];

    # Enable sound with pipewire.
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  flake.modules.homeManager.audio = { pkgs, ... }: {
    home.packages = with pkgs; [
      pavucontrol
      playerctl
      wiremix
    ];
  };
}
