{
  flake.modules.homeManager.pkgs-dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gcc # Doom builds tree-sitter grammars with it
        geckodriver
        gh
        joker
        jq
        sqlitebrowser
        youplot # cli plots
      ];
    };
}
