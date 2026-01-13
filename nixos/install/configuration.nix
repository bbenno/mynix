{
  modulesPath,
  disko,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")

    disko.nixosModules.disko
  ];

  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  services.openssh.enable = true;
}
