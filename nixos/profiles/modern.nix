{ pkgs, lib, srvos, ... }:
{
  imports = [
    # Upstream broken??
    # srvos.nixosModules.mixins-mdns
    srvos.nixosModules.mixins-nix-experimental
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  environment.ldso32 = null;

  boot.initrd.systemd.enable = lib.mkDefault true;

  networking.nftables.enable = true;

  services.userborn.enable = lib.mkDefault true;

  # Upstream: "`true` if stateVersion is older than 23.11"
  boot.swraid.enable = false;
}
