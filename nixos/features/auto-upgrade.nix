{ config, lib, ... }:

let
  cfg = config.mynix;
in
{
  options.mynix = {
  };

  config = {
    system.autoUpgrade = {
      enable = true;
      # We do not want any troubles at weekend, right?
      dates = "Mon..Thu 03:00";
      randomizedDelaySec = "60min";

      allowReboot = lib.mkDefault true;
      # TODO: this is timezone independent
      rebootWindow = {
        lower = "02:00";
        upper = "05:00";
      };
    };
  };
}
