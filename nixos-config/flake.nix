{
  description = "foo";

  inputs = {
    nixpkgs-stable.url = "nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";
    home-manager-stable = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    # home-manager-unstable = { url = "github:nix-community/home-manager/master"; inputs.nixpkgs.follows = "nixpkgs-unstable"; };
    mangowm = {
      url = "github:mangowm/mango/0.19.9";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs-stable";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-stable";
    };
    # TODO: consider replacing with a ~10-line lib.fileset import (vimjoyer/nixconf flake.nix) once dendritic has proven itself;
    #       his filter only skips `_` file names, add a whole-path `/_` check
    import-tree.url = "github:denful/import-tree";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.import-tree ./modules)
      ];
    };
}
