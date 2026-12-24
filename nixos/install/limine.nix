# Limine instead of GRUB; its files need a FAT /boot, also on BIOS.
{ lib, ... }:
{
  boot.loader.grub.enable = lib.mkForce false;
  boot.loader.limine = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
  };
}
