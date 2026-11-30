{
  flake.modules.nixos.nnn = { pkgs, ... }: {
    environment.systemPackages = [ (pkgs.nnn.override { withNerdIcons = true; }) ];
  };

  flake.modules.homeManager.nnn = {
    xdg.configFile."fish/nnn.fish".source = ./nnn.fish;
  };

  flake.modules.homeManager.nnn-preview = { pkgs, ... }: {
    home.packages = [ pkgs.chafa ];
  };
}
