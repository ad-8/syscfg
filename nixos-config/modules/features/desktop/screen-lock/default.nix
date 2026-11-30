{
  flake.modules.nixos.screen-lock = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      swayidle
      wlopm
    ];
  };

  flake.modules.homeManager.screen-lock = { pkgs, ... }: {
    home.packages = [ pkgs.swaylock ];
  };
}
