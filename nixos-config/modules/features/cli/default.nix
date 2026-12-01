{ config, ... }:

{
  flake.modules.homeManager.cli.imports = with config.flake.modules.homeManager; [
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
