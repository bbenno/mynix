{ lib, ... }:
{
  environment.ldso32 = null;

  boot.initrd.systemd.enable = lib.mkDefault true;
  services.userborn.enable = lib.mkDefault true;
}
