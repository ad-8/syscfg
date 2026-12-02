{
  flake.modules.homeManager.rust =
    { pkgs, ... }:
    {
      # TODO evaluate Rust packages
      home.packages = with pkgs; [
        cargo
        cargo-outdated
        clippy
        rust-analyzer
        rustc
        rustfmt
      ];
    };
}
