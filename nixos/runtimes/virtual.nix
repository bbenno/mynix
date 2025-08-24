{ lib, modulesPath, ... }:
{
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"
    #"${modulesPath}/profiles/minimal.nix"
    ../features/autologin.nix
  ];

  powerManagement.enable = false;

  #fileSystems."/" = {
  #  device = "/dev/disk/by-label/nixos";
  #  #autoResize = true;
  #  fsType = "ext4";
  #};

  ##boot.growPartition = true;
  #boot.loader = {
  #  grub.device = "/dev/vda";
  #  grub.splashImage = null;
  #  timeout = 1;
  #};

  #documentation.man.enable = true;
  #documentation.enable = true;

  #fonts.fontconfig.enable = lib.mkDefault false;
}
