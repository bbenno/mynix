# NixOS Configuration related to Hetzner Cloud vServers.
{ config, lib, ... }:
let
  cfg = config.mynix.runtime.hetzner;
in
{
  options.mynix.runtime.hetzner.interface = lib.mkOption {
    type = lib.types.str;
    default = "enp1s0";
    description = "Public network interface that receives `ipv6Address`.";
  };

  options.mynix.runtime.hetzner.ipv6Address = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "2a01:4f8:1:2::1/64";
    description = ''
      Static IPv6 address of the server. Router advertisements only provide
      the route, so the address and the gateway `fe80::1` are set here.
    '';
  };

  config = {
    networking.nameservers = [
      # Hetzner DNS IPv4
      "185.12.64.1"
      "185.12.64.2"
      # Hetzner DNS IPv6
      "2a01:4ff:ff00::add:1"
      "2a01:4ff:ff00::add:2"
    ];

    # Only one .network applies per link; sort before cloud-init's unit.
    # Private-network NICs stay with cloud-init.
    systemd.network.networks."05-hetzner" = lib.mkIf (cfg.ipv6Address != null) {
      matchConfig.Name = cfg.interface;
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      address = [ cfg.ipv6Address ];
      routes = [ { Gateway = "fe80::1"; } ];
    };
  };
}
