{
  config,
  lib,
  ...
}:
let
  cfg = config.mynix;
in
{
  options.mynix = {
    gc-retention = lib.mkOption {
      type = lib.types.str;
      default = "14d";
    };
  };

  config = {
    nix.gc = {
      automatic = true;
      options = "--delete-older-than ${cfg.gc-retention}";
      persistent = false;
      dates = "5:00"; # daily
      # randomizedDelaySec = "60min";
    };
  };
}
