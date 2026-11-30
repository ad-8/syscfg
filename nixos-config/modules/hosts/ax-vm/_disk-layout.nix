{ encrypted }:

let
  rootFileSystem = {
    type = "filesystem";
    format = "ext4";
    mountpoint = "/";
  };
in
{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/vda";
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
        };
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
        };
      };
    };
  };
}
