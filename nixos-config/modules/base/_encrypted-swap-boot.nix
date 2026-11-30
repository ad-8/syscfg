{ pkgs, ... }:
{
  console.earlySetup = true;
  boot.initrd.systemd.enable = true;
  boot.initrd.luks.devices = {
    cryptroot.crypttabExtraOpts = [ "password-cache=yes" ];
    cryptswap.crypttabExtraOpts = [ "password-cache=yes" ];
  };
  boot.initrd.systemd.contents."/etc/systemd/system/systemd-cryptsetup@cryptswap.service.d/root-first.conf".source =
    pkgs.writeText "cryptswap-root-first.conf" ''
      [Unit]
      Requires=systemd-cryptsetup@cryptroot.service
      After=systemd-cryptsetup@cryptroot.service
    '';
}
