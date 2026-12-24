# Magic packet on NetworkManager's wired connections; the firmware has to allow it too.
{ config, lib, ... }:
{
  networking.networkmanager.settings.connection = lib.mkIf config.networking.networkmanager.enable {
    "ethernet.wake-on-lan" = lib.mkDefault 64;
  };
}
