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
}
