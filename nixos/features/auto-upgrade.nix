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
      allowReboot = lib.mkDefault true;
    };
  };
}
