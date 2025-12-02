{
  modulesPath,
  ...
}:
{
  imports = [ (modulesPath + "/virtualisation/proxmox-image.nix") ];

  proxmox = {
    qemuConf = {
      memory = 4 * 1024; # MB
      bios = "ovmf"; # for systemd-boot
    };
  };

  virtualisation.diskSize = 20 * 1024; # MB
}
