{
  lib,
  ...
}:

# BIOS compatible GPT partition
let
  disks = [ "/dev/sda" ];
in
{
  disko.devices.disk = lib.genAttrs disks (dev: {
    device = lib.mkDefault dev;
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        # for BIOS boot
        boot = {
          name = "boot";
          size = "1M";
          type = "EF02";
        };

        # EFI partition
        #ESP = {
        #  size = "500M";
        #  type = "EF00";
        #  content = {
        #    type = "filesystem";
        #    format = "vfat";
        #    mountpoint = "/boot/efi";
        #  };
        #};

        esp = {
          name = "ESP";
          size = "500M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
          };
        };

        root = {
          name = "root";
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  });
}
