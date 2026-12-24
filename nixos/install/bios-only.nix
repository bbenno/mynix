{
  lib,
  ...
}:

let
  inherit (lib) mkForce;
in
{
  boot.loader.efi.canTouchEfiVariables = mkForce false;
  boot.loader.grub.efiInstallAsRemovable = mkForce false;
  boot.loader.grub.efiSupport = mkForce false;
  boot.loader.limine = {
    efiInstallAsRemovable = mkForce false;
    efiSupport = mkForce false;
    biosSupport = true;
    biosDevice = lib.mkDefault "/dev/sda";
  };
}
