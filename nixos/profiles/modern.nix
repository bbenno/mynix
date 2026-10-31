{
  config,
  pkgs,
  lib,
  ...
}:
{
  boot.kernelPackages = pkgs.linuxPackages_latest;

  environment.ldso32 = null;

  boot.initrd.systemd.enable = lib.mkDefault true;

  # if you have Docker enabled you will not be able to use nftables without intervention.
  # Docker uses iptables internally to setup NAT for containers.
  networking.nftables.enable = lib.mkDefault (!config.virtualisation.docker.enable);

  services.userborn.enable = lib.mkDefault true;

  # Rust-based bashless initialization system for systemd initrd
  #system.nixos-init.enable = true;
  #system.etc.overlay.enable = true; # required by nixos-init

  boot.swraid.enable = false;
}
