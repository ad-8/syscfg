{ device, encrypted, swapSize ? null }:

let
  partitionDevice = number: priority: {
    inherit priority;
    device = "${device}-part${toString number}";
  };
  rootFileSystem = {
    type = "filesystem";
    format = "ext4";
    mountpoint = "/";
  };
in
if swapSize != null && !encrypted then
  throw "_disk-layout.nix: swap is always encrypted, so swapSize needs encrypted = true"
else if swapSize != null && (builtins.match "/dev/disk/by-id/[^/]+" device == null
  || builtins.match ".*-part[0-9]+" device != null) then
  throw "_disk-layout.nix: swap layouts need a whole-disk /dev/disk/by-id path, got ${device}"
else
{
  disko.devices.disk.main = {
    type = "disk";
    inherit device;
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [
              "fmask=0077"
              "dmask=0077"
            ];
          };
        } // (if swapSize == null then { } else partitionDevice 1 1000);
        root = {
          size = "100%";
          content =
            if encrypted then
              {
                type = "luks";
                name = "cryptroot";
                askPassword = true;
                extraFormatArgs = [ "--type luks2" ];
                content = rootFileSystem;
              }
            else
              rootFileSystem;
        } // (if swapSize == null then { } else partitionDevice 3 1200);
      } // (if swapSize == null then { } else {
        swap = {
          size = swapSize;
          content = {
            type = "luks";
            name = "cryptswap";
            askPassword = true;
            extraFormatArgs = [ "--type luks2" ];
            content.type = "swap";
          };
        } // partitionDevice 2 1100;
      });
    };
  };
}
