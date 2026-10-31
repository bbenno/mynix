# NixOS configs for desktop used by non-expert.
#
# See also:
# - https://github.com/yvan-sraka/ricochets/blob/main/nixos/opiniated.nix

{
  lib,
  pkgs,
  ...
}:
{
  # Desktops are not always on at night: run daily and catch up missed runs.
  system.autoUpgrade.dates = "daily";
  nix.gc.dates = "daily";
  nix.gc.persistent = true;
  # Reboot on demand, not on a schedule.
  system.autoUpgrade.allowReboot = false;

  # Enable OpenGL (3D hardware-accelerated graphics).
  hardware.graphics.enable = true;

  services.flatpak.enable = true;
  xdg.portal.enable = true;
  xdg.portal.extraPortals = lib.mkDefault [ pkgs.xdg-desktop-portal-gtk ];

  # Enable NextDNS (custom DNS that blocks ads by default).
  services.nextdns.enable = true;
  services.openssh.enable = true;
  services.pipewire.jack.enable = true;
  services.power-profiles-daemon.enable = true;
  services.printing.enable = true;

  # Make Linux programs that would normally not work on NixOS still work.
  services.envfs.enable = true;
  programs.nix-ld.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

}
