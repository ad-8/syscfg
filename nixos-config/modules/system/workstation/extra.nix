{
  flake.modules.homeManager.pkgs-extra =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        age
        chafa
        gum
        imagemagick
        pdftk
        steam-run
        unzip
        wireguard-tools
      ];
    };
}
