{ lib, pkgs, ... }:
{
  options.desktop.kanata.command = lib.mkOption {
    default = "${pkgs.kanata}/bin/kanata -c ~/.config/kanata/config.kbd";
    description = "Command to run kanata";
    readOnly = true;
    type = lib.types.str;
  };
}
