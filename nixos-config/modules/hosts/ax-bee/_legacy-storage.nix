{
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/b1dbfd08-d54a-4715-aa93-9519124867b1";
    fsType = "ext4";
  };

  boot.initrd.luks.devices."luks-7b95556f-f3e0-429b-b3fe-34f1c73423a6".device =
    "/dev/disk/by-uuid/7b95556f-f3e0-429b-b3fe-34f1c73423a6";

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/4EC0-73FB";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/98412b47-e496-4aa5-915a-3dffe5389c41"; }
  ];

  boot.initrd.luks.devices."luks-1101d87b-2380-4455-a516-1dda026f32e3".device =
    "/dev/disk/by-uuid/1101d87b-2380-4455-a516-1dda026f32e3";
}
