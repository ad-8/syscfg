{
  flake.modules.homeManager.pkgs-extra =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gum
        imagemagick
        pdftk
        steam-run
        unzip
        wireguard-tools
      ];
    };
}
