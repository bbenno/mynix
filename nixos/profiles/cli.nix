{ pkgs, ... }:
{
  environment.systemPackages = builtins.attrValues {
    inherit (pkgs) lf ncdu rsync;
  };

  programs.starship.enable = true;
  programs.less.enable = true;
  programs.tmux = {
    enable = true;
    clock24 = true;
  };
  programs.neovim = {
    #enable = true;
    defaultEditor = true;

    withPython3 = false;
    withRuby = false;

    vimAlias = true;
    viAlias = true;
  };
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting # Disable greeting
    '';
  };
}
