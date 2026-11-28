{
  flake.modules.homeManager.pkgs-dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        geckodriver
        gh
        joker
        jq
        sqlitebrowser
        youplot # cli plots
        gcc
      ];
    };
}
