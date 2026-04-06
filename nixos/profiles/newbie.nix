# NixOS configs for desktop used by non-expert.
#
# See also:
# - https://github.com/yvan-sraka/ricochets/blob/main/nixos/opiniated.nix

{
  config,
  pkgs,
  ...
}:
{
  # Enable OpenGL (3D hardware-accelerated graphics).
  hardware.graphics.enable = true;

  services.flatpak.enable = true;
  xdg.portal.enable = true;

  # Enable NextDNS (custom DNS that blocks ads by default).
  services.nextdns.enable = true;
  services.openssh.enable = true;
  services.pipewire.jack.enable = true;
  services.power-profiles-daemon.enable = true;
  services.printing.enable = true;

  # Make Linux programs that would normally not work on NixOS still work.
  services.envfs.enable = true;
  programs.nix-ld.enable = true;

  nix.gc.automatic = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  system.autoUpgrade.enable = true;
}
