# Metric-compatible replacements for Windows fonts, so Office documents keep their layout.
{ lib, pkgs, ... }:
{
  fonts.packages = with pkgs; [
    liberation_ttf # Arial, Times New Roman, Courier New
    carlito # Calibri
    caladea # Cambria
  ];
  fonts.fontconfig.defaultFonts = {
    sansSerif = lib.mkDefault [ "Liberation Sans" ];
    serif = lib.mkDefault [ "Liberation Serif" ];
    monospace = lib.mkDefault [ "Liberation Mono" ];
  };
}
