# NixOS Configuration related to Hetzner Cloud vServers.
{ srvos, ... }:
{
  imports = [
    srvos.nixosModules.hardware-hetzner-cloud
    ./virtual.nix
  ];

  networking.nameservers = [
    # Hetzner DNS IPv4
    "185.12.64.1"
    "185.12.64.2"
    # Hetzner DNS IPv6
    "2a01:4ff:ff00::add:1"
    "2a01:4ff:ff00::add:2"
  ];

  #boot.loader.grub.device = "/dev/sda";
}
