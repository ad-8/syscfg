{
  flake.modules.homeManager.gleam =
    { pkgs, ... }:
    {
      # TODO evaluate Gleam
      home.packages = with pkgs; [
        gleam
        beamPackages.erlang
        beamPackages.rebar3
      ];
    };
}
