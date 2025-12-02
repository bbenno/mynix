{
  lib,
  modulesPath,
  ...
}:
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

  services.cloud-init.settings = {
    cloud_init_logging = {
      loggers = {
        cloudinit.level = "WARNING";
      };
      handlers = {
        stream.level = "WARNING";
        logfile.level = "WARNING";
      };
    };
  };
}
