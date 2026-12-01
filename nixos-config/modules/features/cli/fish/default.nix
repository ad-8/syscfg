{ config, ... }:

{
  flake.modules.homeManager.fish = {
    imports = [ config.flake.modules.homeManager.nnn ];

    xdg.configFile = {
      "fish/config.fish".source = ./config.fish;
      "fish/functions/rfv.fish".source = ./functions/rfv.fish;
      "fish/functions/rfvuuu.fish".source = ./functions/rfvuuu.fish;
      "fish/functions/y.fish".source = ./functions/y.fish;
    };
  };
}
