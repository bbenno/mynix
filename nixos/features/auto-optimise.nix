{
  config,
  ...
}:
{
  nix.optimise = {
    automatic = true;
    dates = [ "Mon, 01:30" ];
  };
}
