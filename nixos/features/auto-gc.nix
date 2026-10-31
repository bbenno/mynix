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
      example = "30d";
      description = "Garbage collection deletes generations older than this (`--delete-older-than`).";
    };
  };

  config = {
    nix.gc = {
      automatic = true;
      options = "--delete-older-than ${cfg.gc-retention}";
      persistent = lib.mkDefault false;
      dates = lib.mkDefault "5:00"; # daily
      # randomizedDelaySec = "60min";
    };
  };
}
