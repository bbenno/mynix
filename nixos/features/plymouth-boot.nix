{
  lib,
  pkgs,
  ...
}:
# https://wiki.nixos.org/wiki/Plymouth
{
  boot = {
    plymouth =
      let
        theme_name = "colorful_loop";
      in
      {
        enable = true;
        themePackages = [
          # By default we would install all themes
          (pkgs.adi1090x-plymouth-themes.override {
            selected_themes = [ theme_name ];
          })
        ];
      };

    # Enable "Silent boot"
    consoleLogLevel = 3;
    initrd.verbose = lib.mkIf (lib.versionOlder lib.version "26.05") false;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];
    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed
    loader.timeout = lib.mkOverride 500 0;
  };
}
