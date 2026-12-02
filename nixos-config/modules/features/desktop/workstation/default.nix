{ config, ... }:

{
  flake.modules.nixos.workstation =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        auth-agent
        bluetooth
        clojure
        direnv
        file-manager
        secret-service
      ];

      home-manager.sharedModules = [ config.flake.modules.homeManager.workstation ];

      networking.networkmanager.enable = true;

      # -------------------------------------
      fonts.packages = with pkgs; [
        nerd-fonts.hack
      ];
      # -------------------------------------

      environment.systemPackages = [ pkgs.ffmpeg-full ];

      # The firewall is enabled by default on NixOS. Still, explicitly ensure it is enabled
      networking.firewall.enable = true;
      # Open ports in the firewall.
      # networking.firewall.allowedTCPPorts = [ ... ];
      # networking.firewall.allowedUDPPorts = [ ... ];
    };

  # The Home Manager modules for megasync, qt, and secret-service are off on purpose.
  flake.modules.homeManager.workstation.imports = with config.flake.modules.homeManager; [
    doom
    emacs
    gtk
    mime
    mpv
    nnn-preview
    pkgs-dev
    pkgs-extra
    pkgs-gui
    swayimg
    webapps
  ];
}
