{ config, inputs, ... }:

let
  modules = config.flake.modules;
  mkVm = hardware: inputs.nixpkgs-stable.lib.nixosSystem {
    system = "x86_64-linux";
    modules = with modules.nixos; [
      # foundation
      core
      home-manager

      # features
      audio
      emacs

      # cli
      btop

      # host
      ax-vm
      {
        home-manager.users.ax = { pkgs, ... }: {
          imports = with modules.homeManager; [
            emacs
            fastfetch
            fish
            git
            nnn-preview
            starship
            tmux
            vim
          ];

          home.packages = with pkgs; [
            foot
            tealdeer
          ];
        };
      }
    ] ++ hardware;
  };
  mkDiskoVm = encrypted: mkVm [
    inputs.disko.nixosModules.disko
    (import ./_disk-layout.nix { inherit encrypted; })
    ({ modulesPath, ... }: {
      imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];
    })
  ];
in
{
  flake.nixosConfigurations.ax-vm = mkVm [ ./_hardware-configuration.nix ];
  flake.nixosConfigurations.ax-vm-disko = mkDiskoVm false;
  flake.nixosConfigurations.ax-vm-disko-encrypted = mkDiskoVm true;

  flake.modules.nixos.ax-vm =
    { pkgs, ... }:

    {
      services.qemuGuest.enable = true;

      # kept from when ax-vm had home-manager's gtk settings (dconf writes); likely unneeded since 4976ee47
      programs.dconf.enable = true;

      environment.systemPackages = with pkgs; [
        unzip
      ];

      networking.hostName = "ax-vm";

      services.openssh.enable = true;

      system.stateVersion = "25.11";
    };
}
