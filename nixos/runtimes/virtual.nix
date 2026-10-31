{
  lib,
  options,
  modulesPath,
  ...
}:
{
  imports = [
    "${modulesPath}/profiles/qemu-guest.nix"
    #"${modulesPath}/profiles/minimal.nix"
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
    # Users and hostname are declarative (userborn, immutable /etc/passwd).
    preserve_hostname = lib.mkForce true;
    # Upstream defaults minus modules that conflict with that.
    cloud_init_modules = lib.mkForce (
      lib.filter
        (
          m:
          !lib.elem m [
            "users-groups" # fails on `passwd -l root`
            "update_hostname" # would rename the host
          ]
        )
        (
          lib.concatMap (d: (d.value.cloud_init_modules or { content = [ ]; }).content) (
            lib.filter (
              d: d.file != toString ./virtual.nix
            ) options.services.cloud-init.settings.definitionsWithLocations
          )
        )
    );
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
