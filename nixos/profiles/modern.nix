{
  config,
  pkgs,
  lib,
  ...
}:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  environment.ldso32 = null;

  # Scripted initrd was removed in 26.05; systemd stage 1 is the only mode there.
  boot.initrd.systemd.enable = lib.mkIf (lib.versionOlder lib.version "26.05") (lib.mkDefault true);

  # if you have Docker enabled you will not be able to use nftables without intervention.
  # Docker uses iptables internally to setup NAT for containers.
  networking.nftables.enable = lib.mkDefault (!config.virtualisation.docker.enable);

  services.userborn.enable = lib.mkDefault true;

  boot.swraid.enable = false;
}
