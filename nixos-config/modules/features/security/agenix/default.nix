{ inputs, ... }:

{
  flake.modules.nixos.agenix =
    { pkgs, ... }:
    {
      key = toString ./default.nix;
      imports = [ inputs.agenix.nixosModules.default ];
      environment.systemPackages = [ pkgs.age ];
    };
}
