# FAT /boot next to the BIOS boot partition.
{ ... }:
{
  disko.devices.disk.main.content.partitions.esp = {
    size = "500M";
    type = "EF00";
    content = {
      type = "filesystem";
      format = "vfat";
      mountpoint = "/boot";
    };
  };
}
