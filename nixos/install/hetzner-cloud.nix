{ ... }:
{
  disko.devices.disk = {
    main = {
      type = "disk";
      device = "/dev/sda";
      content = {
        type = "gpt";
        partitions = {

          # BIOS boot partition (1MB)
          boot = {
            size = "1M";
            type = "EF02"; # BIOS boot partition
            attributes = [ 0 ]; # partition attribute
          };

          # EFI partition
          #ESP = {
          #  size = "244M";
          #  type = "EF00"; # EFI system partition
          #  content = {
          #    type = "filesystem";
          #    format = "vfat";
          #    mountpoint = "/boot/efi";
          #  };
          #};

          root = {
            size = "100%";
            type = "8300"; # Linux filesystem
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };

        };
      };
    };
  };
}
