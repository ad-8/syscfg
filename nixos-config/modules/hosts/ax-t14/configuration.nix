{ config, inputs, ... }:

let
  modules = config.flake.modules;
in
{
  flake.nixosConfigurations.ax-t14 = inputs.nixpkgs-stable.lib.nixosSystem {
    modules = with modules.nixos; [
      # foundation
      agenix
      core-settings
      core-cli-tools
      home-manager

      # role
      audio
      mango
      workstation

      # features
      emacs
      syncthing
      keyd
      wireguard
      zfs
      firefox
      restic

      # host
      ax-t14
    ];
  };

  flake.modules.nixos.ax-t14 = {
    imports = [
      ./_hardware-configuration.nix
    ];

    # ignore short presses of the power button entirely. Long-pressing your power button (5 seconds or longer)
    # to do a hard reset is handled by your machine’s BIOS/EFI and thus still possible.
    # (https://wiki.nixos.org/wiki/Systemd/logind)
    services.logind.settings.Login.HandlePowerKey = "ignore"; # started working after a reboot

    # laptop battery info via `upower --dump`
    services.upower.enable = true;

     
    boot.initrd.luks.devices."luks-e1dfec59-cedb-4e3c-86a6-5dd33c82edc5".device = "/dev/disk/by-uuid/e1dfec59-cedb-4e3c-86a6-5dd33c82edc5";

    networking.hostName = "ax-t14";

    networking.hostId = "18289c90"; # generated via `head -c4 /dev/urandom | od -A none -t x4`

    system.stateVersion = "26.11";
    home-manager.users.ax.home.stateVersion = "26.11";
  };
}
