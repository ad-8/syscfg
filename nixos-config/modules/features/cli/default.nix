{ config, ... }:

{
  flake.modules.nixos.core-cli-tools =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.nixos.nnn ];

      home-manager.sharedModules = [ config.flake.modules.homeManager.core-cli-tools ];

      environment.systemPackages = with pkgs; [
        babashka
        bat
        delta
        eza
        fd
        file
        fzf
        htop
        inxi # Full featured CLI system information tool
        lm_sensors # provides `sensors` cmd to show cpu temp etc.
        ncdu
        nh
        nil # Nix language server
        nixfmt
        pciutils # lspci and more
        psmisc # provides killall
        ripgrep
        smartmontools
        tokei
        tree
        usbutils # lsusb and more
        wget
        zoxide
      ];
    };

  flake.modules.homeManager.core-cli-tools.imports = with config.flake.modules.homeManager; [
    btop
    fastfetch
    fish
    git
    starship
    tealdeer
    tmux
    vim
  ];
}
