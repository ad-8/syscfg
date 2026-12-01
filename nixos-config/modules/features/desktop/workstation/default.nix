{ config, ... }:

{
  flake.modules.nixos.workstation =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        auth-agent
        bluetooth
        file-manager
        secret-service
      ];

      home-manager.sharedModules = [ config.flake.modules.homeManager.workstation ];

      networking.networkmanager.enable = true;

      # https://wiki.nixos.org/wiki/WireGuard#wg-quick_issues_with_NetworkManager
      # didn't have this problem, but for me,
      # prevents DNS leaks and works well with `wg-quick up`
      networking.networkmanager.dns = "systemd-resolved";
      services.resolved.enable = true;

      programs.java.enable = true;
      # -------------------------------------
      fonts.packages = with pkgs; [
        nerd-fonts.hack
      ];
      # -------------------------------------

      environment.systemPackages = [ pkgs.ffmpeg-full ];

      programs.direnv.enable = true;

      # The firewall is enabled by default on NixOS. Still, explicitly ensure it is enabled
      networking.firewall.enable = true;
      # Open ports in the firewall.
      # networking.firewall.allowedTCPPorts = [ ... ];
      # networking.firewall.allowedUDPPorts = [ ... ];
    };

  # The Home Manager modules for megasync, qt, and secret-service are off on purpose.
  flake.modules.homeManager.workstation.imports = with config.flake.modules.homeManager; [
    btop
    clojure
    doom
    emacs
    fastfetch
    fish
    git
    gtk
    mime
    # TODO blocked rebuilt on 2026-11-29 (The failure is in rusty-v8, a dependency of Deno, which yt-dlp pulls in ...)
    # mpv
    nnn-preview
    pkgs-dev
    pkgs-extra
    pkgs-gui
    starship
    swayimg
    tealdeer
    tmux
    vim
    webapps
  ];
}
