{
  flake.modules.homeManager.rust =
    { pkgs, ... }:
    {
      # TODO evaluate Rust packages
      home.packages = with pkgs; [
        cargo
        cargo-outdated
        clippy
        gcc # Provides cc for linking Rust binaries.
        rust-analyzer
        rustc
        rustfmt
      ];
    };
}
