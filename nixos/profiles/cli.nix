{ pkgs, ... }:
{
  environment.systemPackages = builtins.attrValues {
    inherit (pkgs) lf ncdu rsync;
  };

  programs = {
    starship.enable = true;
    less.enable = true;
    tmux = {
      enable = true;
      clock24 = true;
    };
    #neovim = {
    #  enable = true;
    ##  defaultEditor = true;

    #  withPython3 = false;
    #  withRuby = false;

    #  vimAlias = true;
    #  viAlias = true;
    #};
  };
}
