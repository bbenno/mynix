{ ... }:
{
  disko.devices.disk = {
    main = {
      type = "disk";
      device = "/dev/sda";
      content = {
        type = "gpt";
        partitions = {

          boot = {
            size = "1M";
            type = "EF02"; # BIOS boot partition
            attributes = [ 0 ]; # partition attribute
          };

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
