# Stays reachable: no suspend or hibernate, Wake-on-LAN on wired NetworkManager connections.
{ config, lib, ... }:
{
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowSuspendThenHibernate = false;
    AllowHybridSleep = false;
  };

  # Magic packet; the firmware has to allow it too.
  networking.networkmanager.settings.connection = lib.mkIf config.networking.networkmanager.enable {
    "ethernet.wake-on-lan" = lib.mkDefault 64;
  };
}
