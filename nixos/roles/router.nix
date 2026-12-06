# net.ipv4.conf.*.rp_filter is left to the distro default (loose); strict
# mode breaks asymmetric routing. Redirect acceptance is already off once
# forwarding is on.
{ config, lib, ... }:
{
  options.mynix.router.filterForward = lib.mkEnableOption ''
    default-drop of forwarded traffic by the NixOS firewall.
    Forwarding paths must then be opened in `networking.firewall.filterForward` rules'';

  config = {
    boot.kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      "net.ipv4.conf.all.send_redirects" = 0;
    };
    networking.nftables.enable = true;
    networking.firewall.filterForward = config.mynix.router.filterForward;
  };
}
