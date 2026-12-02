{ config, ... }:

{
  flake.modules.nixos.clojure = {
    programs.java.enable = true;

    home-manager.sharedModules = [ config.flake.modules.homeManager.clojure ];
  };

  flake.modules.homeManager.clojure =
    { pkgs, ... }:
    {
      home.file.".clojure/deps.edn".source = ./deps.edn;

      home.packages = with pkgs; [
        clojure
        clojure-lsp
        leiningen
      ];
    };
}
