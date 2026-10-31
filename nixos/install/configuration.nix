{
  lib,
  modulesPath,
  ...
}@args:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ]
  # disko comes from the consumer via specialArgs.
  ++ lib.optional (args ? disko) args.disko.nixosModules.disko;

  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  services.openssh.enable = true;
}
