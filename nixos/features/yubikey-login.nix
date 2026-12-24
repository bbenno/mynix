# YubiKey (U2F) as sufficient factor for console login, display manager and sudo.
{ pkgs, ... }:
{
  security.pam.u2f = {
    enable = true;
    control = "sufficient";
    settings.cue = true;
  };
  security.pam.services = {
    login.u2fAuth = true;
    lightdm.u2fAuth = true;
    sudo.u2fAuth = true;
  };
  services.pcscd.enable = true;
  services.udev.packages = [ pkgs.yubikey-personalization ];
}
