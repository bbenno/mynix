{ config, ... }:

let
  cfg = config.mynix;
in
{
  options.mynix = {
  };

  config = {
    nix.optimise = {
      automatic = true;
      dates = [ "Mon, 01:30" ];
    };
  };
}
